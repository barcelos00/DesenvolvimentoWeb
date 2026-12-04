<?php
require_once __DIR__ . '/../includes/api.php';

api_require_method('POST');
$user = api_require_login();
if ($user['perfil'] !== 'cliente') {
    api_error('Somente clientes podem iniciar uma negociação.', 403);
}
api_verify_csrf();
$data = api_json_body();
$vehicleId = api_valid_id($data['veiculoId'] ?? null);
$name = trim((string) ($data['nome'] ?? ''));
$interest = trim((string) ($data['interesse'] ?? ''));
$phone = trim((string) ($data['telefone'] ?? ''));
$email = strtolower(trim((string) ($data['email'] ?? '')));
$region = trim((string) ($data['regiao'] ?? ''));
$regions = [
    'Brasília / Plano Piloto', 'Asa Sul', 'Taguatinga', 'Ceilândia',
    'Águas Claras', 'Gama', 'Sobradinho', 'Valparaíso de Goiás',
    'Luziânia', 'Águas Lindas de Goiás'
];

if ($vehicleId === null || $name === '' || strlen($name) > 120 ||
    $interest === '' || strlen($interest) > 2000 || $phone === '' || strlen($phone) > 30 ||
    !filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 190 ||
    !in_array($region, $regions, true)) {
    api_error('Confira os dados da negociação e selecione uma região do DF e entorno.', 400);
}

$pdo = db();
$vehicleQuery = $pdo->prepare(
    "SELECT id FROM veiculos WHERE id = :id AND disponibilidade = 'disponivel'"
);
$vehicleQuery->execute(['id' => $vehicleId]);
if ($vehicleQuery->fetchColumn() === false) {
    api_error('Veículo não encontrado ou indisponível.', 404);
}

$insert = $pdo->prepare(
    "INSERT INTO negociacoes (usuario_id, veiculo_id, nome, interesse, telefone, email, regiao)
     VALUES (:usuario_id, :veiculo_id, :nome, :interesse, :telefone, :email, :regiao)"
);
$insert->execute([
    'usuario_id' => (int) $user['id'],
    'veiculo_id' => $vehicleId,
    'nome' => $name,
    'interesse' => $interest,
    'telefone' => $phone,
    'email' => $email,
    'regiao' => $region,
]);

api_json(['message' => 'Negociação enviada ao administrador. Acompanhe o andamento pelo seu perfil.'], 201);