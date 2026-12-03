-- Somente para demonstração local. Apaga e recria os eventos marcados como [DEMO].
-- Requer que exista um administrador local; o responsável criado fica inativo e não pode entrar.
-- Salvar e copiar este arquivo como UTF-8, sem passá-lo por pipeline de texto do PowerShell.

INSERT INTO usuario (nome, email, senha, tipo, ativo, versao_autenticacao, auth_provider)
SELECT 'Responsável de demonstração', 'responsavel.demo@systemx.invalid', admin.senha,
       'USUARIO', 0, 0, 'LOCAL'
FROM usuario admin
WHERE admin.tipo = 'ADMINISTRADOR'
  AND NOT EXISTS (
      SELECT 1 FROM usuario existente
      WHERE existente.email = 'responsavel.demo@systemx.invalid'
  )
ORDER BY admin.id
LIMIT 1;

DELETE FROM auditoria WHERE detalhes LIKE '[DEMO]%';

INSERT INTO auditoria (usuario_id, acao, entidade, registro_id, conta_id, data, detalhes)
SELECT responsavel.id, demo.acao, demo.entidade, demo.registro_id, NULL,
       DATE_SUB(UTC_TIMESTAMP(6), INTERVAL demo.dias_antes DAY), demo.detalhes
FROM (
    SELECT 'Alteração de status' acao, 'Processo' entidade, 9001 registro_id, 1 dias_antes,
           '[DEMO] Processo fictício atualizado para Em análise.' detalhes
    UNION ALL SELECT 'Solicitação de WhatsApp', 'Processo', 9002, 2,
           '[DEMO] Mensagem de acompanhamento simulada; nenhum contato foi enviado.'
    UNION ALL SELECT 'Baixa concluída', 'Processo', 9003, 3,
           '[DEMO] Baixa registrada para demonstrar o histórico; nenhuma operação real ocorreu.'
    UNION ALL SELECT 'Empresa cadastrada', 'Empresa', 9101, 4,
           '[DEMO] Empresa fictícia cadastrada para demonstração.'
    UNION ALL SELECT 'Alteração de status', 'Processo', 9004, 5,
           '[DEMO] Processo fictício atualizado para Aguardando documentos.'
    UNION ALL SELECT 'Empresa suspensa', 'Empresa', 9102, 6,
           '[DEMO] Suspensão simulada; nenhum acesso real foi alterado.'
    UNION ALL SELECT 'Solicitação de WhatsApp', 'Processo', 9005, 7,
           '[DEMO] Lembrete fictício preparado; nenhum contato foi enviado.'
    UNION ALL SELECT 'Empresa reativada', 'Empresa', 9102, 8,
           '[DEMO] Reativação simulada de empresa fictícia.'
    UNION ALL SELECT 'Alteração de status', 'Processo', 9006, 9,
           '[DEMO] Processo fictício atualizado para Concluído.'
    UNION ALL SELECT 'Baixa concluída', 'Processo', 9007, 10,
           '[DEMO] Conclusão simulada para demonstrar uma baixa no histórico.'
    UNION ALL SELECT 'Empresa cadastrada', 'Empresa', 9103, 12,
           '[DEMO] Segundo cadastro fictício para demonstrar a busca por período.'
    UNION ALL SELECT 'Alteração de status', 'Processo', 9008, 14,
           '[DEMO] Processo fictício atualizado para Em revisão.'
) AS demo
CROSS JOIN usuario responsavel
WHERE responsavel.email = 'responsavel.demo@systemx.invalid';
