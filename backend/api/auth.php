<?php
require_once __DIR__ . '/../includes/api.php';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $user = api_current_user();
    $administrators = db()->query(
        "SELECT email FROM usuarios WHERE perfil = 'admin'"
    )->fetchAll(PDO::FETCH_COLUMN);
    $adminSetupAvailable = count($administrators) === 0 ||
        (count($administrators) === 1 && $administrators[0] === 'admin@softcar.local');
    api_json([
        'user' => $user ? api_public_user($user) : null,
        'csrfToken' => api_csrf_token(),
        'adminSetupAvailable' => $adminSetupAvailable,
    ]);
}

api_require_method('POST');
api_verify_csrf();
$data = api_json_body();
$action = $_GET['acao'] ?? $_GET['action'] ?? $data['action'] ?? '';
$pdo = db();

switch ($action) {
    case 'login':
        $email = strtolower(trim((string) ($data['email'] ?? '')));
        $password = (string) ($data['senha'] ?? $data['password'] ?? '');
        if (!filter_var($email, FILTER_VALIDATE_EMAIL) || $password === '') {
            api_error('Informe um e-mail e uma senha.', 400);
        }

        $query = $pdo->prepare(
            'SELECT id, nome, email, senha_hash, perfil FROM usuarios WHERE email = :email'
        );
        $query->execute(['email' => $email]);
        $user = $query->fetch();

        if ($user === false || !password_verify($password, $user['senha_hash'])) {
            api_error('E-mail ou senha incorretos.', 401);
        }

        api_json(api_sign_in($user));

    case 'setup-admin':
        if (!in_array($_SERVER['REMOTE_ADDR'] ?? '', ['127.0.0.1', '::1'], true)) {
            api_error('A configuração inicial só pode ser feita neste computador.', 403);
        }

        $name = trim((string) ($data['nome'] ?? ''));
        $email = strtolower(trim((string) ($data['email'] ?? '')));
        $password = (string) ($data['senha'] ?? '');
        $confirmation = (string) ($data['confirmarSenha'] ?? '');
        if ($name === '' || strlen($name) > 120 || !filter_var($email, FILTER_VALIDATE_EMAIL)) {
            api_error('Informe nome e e-mail válidos.', 400);
        }
        if (strlen($password) < 6 || $password !== $confirmation) {
            api_error('Confira a senha e sua confirmação (mínimo de 6 caracteres).', 400);
        }

        $pdo = db();
        $lock = $pdo->query("SELECT GET_LOCK('softcar_admin_setup', 10)")->fetchColumn();
        if ((int) $lock !== 1) {
            api_error('Não foi possível iniciar a configuração. Tente novamente.', 503);
        }

        $setupError = '';
        $user = null;
        try {
            $existingAdmins = $pdo->query(
                "SELECT id, email FROM usuarios WHERE perfil = 'admin'"
            )->fetchAll(PDO::FETCH_ASSOC);
            if (count($existingAdmins) > 1 ||
                (count($existingAdmins) === 1 && $existingAdmins[0]['email'] !== 'admin@softcar.local')) {
                $setupError = 'O administrador inicial já foi criado.';
            } else {
                try {
                    $passwordHash = password_hash($password, PASSWORD_DEFAULT);
                    if (count($existingAdmins) === 1) {
                        $userId = (int) $existingAdmins[0]['id'];
                        $query = $pdo->prepare(
                            'UPDATE usuarios
                             SET nome = :nome, email = :email, senha_hash = :senha_hash
                             WHERE id = :id'
                        );
                        $query->execute([
                            'nome' => $name,
                            'email' => $email,
                            'senha_hash' => $passwordHash,
                            'id' => $userId,
                        ]);
                    } else {
                        $query = $pdo->prepare(
                            "INSERT INTO usuarios (nome, email, senha_hash, perfil)
                             VALUES (:nome, :email, :senha_hash, 'admin')"
                        );
                        $query->execute([
                            'nome' => $name,
                            'email' => $email,
                            'senha_hash' => $passwordHash,
                        ]);
                        $userId = (int) $pdo->lastInsertId();
                    }
                    $user = [
                        'id' => $userId,
                        'nome' => $name,
                        'email' => $email,
                        'perfil' => 'admin',
                    ];
                } catch (PDOException $exception) {
                    if ($exception->getCode() !== '23000') {
                        throw $exception;
                    }
                    $setupError = 'Este e-mail já está cadastrado.';
                }
            }
        } finally {
            $pdo->query("SELECT RELEASE_LOCK('softcar_admin_setup')");
        }

        if ($setupError !== '') {
            api_error($setupError, 409);
        }
        if ($user === null) {
            api_error('Não foi possível criar a conta administrativa.', 500);
        }
        api_json(api_sign_in($user), 201);

    case 'cadastro':
    case 'register':
        $name = trim((string) ($data['nome'] ?? $data['name'] ?? ''));
        $email = strtolower(trim((string) ($data['email'] ?? '')));
        $password = (string) ($data['senha'] ?? $data['password'] ?? '');
        $confirmation = (string) ($data['confirmarSenha'] ?? $password);

        if ($name === '' || strlen($name) > 120 || !filter_var($email, FILTER_VALIDATE_EMAIL)) {
            api_error('Informe nome e e-mail válidos.', 400);
        }
        if (strlen($password) < 6 || $password !== $confirmation) {
            api_error('Confira a senha e sua confirmação (mínimo de 6 caracteres).', 400);
        }

        try {
            $query = $pdo->prepare(
                "INSERT INTO usuarios (nome, email, senha_hash, perfil)
                 VALUES (:nome, :email, :senha_hash, 'cliente')"
            );
            $query->execute([
                'nome' => $name,
                'email' => $email,
                'senha_hash' => password_hash($password, PASSWORD_DEFAULT),
            ]);
        } catch (PDOException $exception) {
            if ($exception->getCode() !== '23000') {
                throw $exception;
            }
            api_error('Este e-mail já está cadastrado.', 409);
        }

        $user = [
            'id' => (int) $pdo->lastInsertId(),
            'nome' => $name,
            'email' => $email,
            'perfil' => 'cliente',
        ];
        api_json(api_sign_in($user), 201);

    case 'sair':
    case 'logout':
        api_require_login();
        $_SESSION = [];
        $cookie = session_get_cookie_params();
        setcookie(session_name(), '', [
            'expires' => time() - 3600,
            'path' => $cookie['path'],
            'secure' => $cookie['secure'],
            'httponly' => true,
            'samesite' => 'Lax',
        ]);
        session_destroy();
        api_json(['message' => 'Sessão encerrada.']);

    default:
        api_error('Ação inválida. Use login, register ou logout.', 400);
}
