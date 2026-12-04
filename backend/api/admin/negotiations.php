<?php
require_once __DIR__ . '/../../includes/api.php';

api_require_method('GET', 'PUT');
api_require_admin();
$pdo = db();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $rows = $pdo->query(
        'SELECT n.id, n.nome, n.interesse, n.telefone, n.email, n.regiao, n.status,
                n.criado_em, n.atualizado_em, u.nome AS conta_nome,
                v.modelo, m.nome AS marca
         FROM negociacoes n
         JOIN usuarios u ON u.id = n.usuario_id
         JOIN veiculos v ON v.id = n.veiculo_id
         JOIN marcas m ON m.id = v.marca_id
         ORDER BY FIELD(n.status, "novo", "em_contato", "visita_agendada", "proposta_enviada", "concluido", "cancelado"), n.criado_em DESC'
    )->fetchAll();
    api_json(['negociacoes' => $rows]);
}

api_verify_csrf();
$id = api_valid_id($_GET['id'] ?? null);
$data = api_json_body();
$status = (string) ($data['status'] ?? '');
$statuses = ['novo', 'em_contato', 'visita_agendada', 'proposta_enviada', 'concluido', 'cancelado'];
if ($id === null || !in_array($status, $statuses, true)) {
    api_error('Negociação ou status inválido.', 400);
}

$update = $pdo->prepare('UPDATE negociacoes SET status = :status WHERE id = :id');
$update->execute(['status' => $status, 'id' => $id]);
if ($update->rowCount() === 0) {
    $exists = $pdo->prepare('SELECT id FROM negociacoes WHERE id = :id');
    $exists->execute(['id' => $id]);
    if ($exists->fetchColumn() === false) {
        api_error('Negociação não encontrada.', 404);
    }
}
api_json(['message' => 'Status da negociação atualizado.']);