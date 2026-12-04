<?php
require_once __DIR__ . '/../includes/api.php';

$user = api_require_login();
$pdo = db();
$userId = (int) $user['id'];

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $query = $pdo->prepare('SELECT nome, email, regiao FROM usuarios WHERE id = :id');
    $query->execute(['id' => $userId]);
    $profile = $query->fetch();
    if ($profile === false) {
        api_error('Usuário não encontrado.', 404);
    }

    $history = $pdo->prepare(
        'SELECT n.id, n.nome, n.interesse, n.telefone, n.email, n.regiao, n.status,
                n.criado_em, n.atualizado_em, v.modelo, m.nome AS marca
         FROM negociacoes n
         JOIN veiculos v ON v.id = n.veiculo_id
         JOIN marcas m ON m.id = v.marca_id
         WHERE n.usuario_id = :usuario_id
         ORDER BY n.criado_em DESC'
    );
    $history->execute(['usuario_id' => $userId]);
    $stores = $pdo->query(
        'SELECT id, nome, regiao, endereco, latitude, longitude FROM lojas ORDER BY id'
    )->fetchAll();
    api_json([
        'usuario' => $profile,
        'negociacoes' => $history->fetchAll(),
        'lojas' => $stores,
    ]);
}

api_require_method('PUT');
api_verify_csrf();
$data = api_json_body();
$name = trim((string) ($data['nome'] ?? ''));
$email = strtolower(trim((string) ($data['email'] ?? '')));
$region = trim((string) ($data['regiao'] ?? ''));
$newPassword = (string) ($data['novaSenha'] ?? '');
$regions = [
    'Brasília / Plano Piloto', 'Asa Sul', 'Taguatinga', 'Ceilândia',
    'Águas Claras', 'Gama', 'Sobradinho', 'Valparaíso de Goiás',
    'Luziânia', 'Águas Lindas de Goiás'
];

if ($name === '' || strlen($name) > 120 || !filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 190) {
    api_error('Informe nome e e-mail válidos.', 400);
}
if ($region !== '' && !in_array($region, $regions, true)) {
    api_error('Selecione uma região do DF e entorno.', 400);
}
if ($newPassword !== '' && strlen($newPassword) < 6) {
    api_error('A nova senha precisa ter pelo menos 6 caracteres.', 400);
}

try {
    $sql = 'UPDATE usuarios SET nome = :nome, email = :email, regiao = :regiao';
    $values = ['nome' => $name, 'email' => $email, 'regiao' => $region ?: null, 'id' => $userId];
    if ($newPassword !== '') {
        $sql .= ', senha_hash = :senha_hash';
        $values['senha_hash'] = password_hash($newPassword, PASSWORD_DEFAULT);
    }
    $update = $pdo->prepare($sql . ' WHERE id = :id');
    $update->execute($values);
} catch (PDOException $exception) {
    if ($exception->getCode() !== '23000') {
        throw $exception;
    }
    api_error('Este e-mail já está vinculado a outra conta.', 409);
}

$_SESSION['user']['nome'] = $name;
$_SESSION['user']['email'] = $email;
api_json([
    'usuario' => array_merge(api_current_user(), ['regiao' => $region ?: null]),
    'message' => 'Perfil atualizado com sucesso.',
]);
