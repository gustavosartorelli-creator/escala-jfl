-- 30/11/2026 (Gustavo): rouparia JML até 15/12 é 08:00–17:20; a partir de 16/12 segue 08:00–17:24. Governanta (G) fica como está.
update esc_turnos set desde = '2026-12-16' where predio_id = 'jml' and sigla = 'R' and desde is null and ate is null;
insert into esc_turnos (predio_id, sigla, nome, inicio, fim, inicio_fds, fim_fds, intervalo_min, departamentos, ordem, ativo, desde, ate)
select predio_id, sigla, nome, '08:00', '17:20', null, null, intervalo_min, departamentos, ordem, true, null, '2026-12-15'
from esc_turnos where predio_id = 'jml' and sigla = 'R' and desde = '2026-12-16';
-- Escala espanhola da Maria Gilda até 16/12 (um sábado trabalha, outro folga): sábado reduzido 08:00–13:40 (4h40 com 1h de intervalo),
-- para fechar 88h em 2 semanas (10 × 8h20 + 4h40) = média de 44h.
update esc_turnos set inicio_fds = '08:00', fim_fds = '13:40' where predio_id = 'jml' and sigla = 'R' and ate = '2026-12-15';
-- Retrato dos turnos nas escalas da Governança JML atualizado para a lista atual.

-- Correção: esc__trg_ping quebrava ao salvar turno ou config (plpgsql exige r.departamento no registro,
-- mesmo dentro de um CASE que não usa). Agora lê os campos via to_jsonb.
create or replace function public.esc__trg_ping() returns trigger language plpgsql security definer set search_path to 'public' as $function$
declare r record; j jsonb;
begin
  r := coalesce(new, old); j := to_jsonb(r);
  if tg_table_name = 'esc_escalas' then
    if tg_op = 'UPDATE' and new.status is not distinct from old.status then return null; end if;
    insert into esc_ping (predio_id, departamento, mes, tipo, por_nome) values (j->>'predio_id', j->>'departamento', (j->>'mes')::date, 'acao', null);
  elsif tg_table_name = 'esc_portaria' then
    insert into esc_ping (predio_id, tipo) values (j->>'predio_id', 'portaria');
  else
    insert into esc_ping (predio_id, departamento, tipo) values (j->>'predio_id', case when tg_table_name = 'esc_funcionarios' then j->>'departamento' end, 'dados');
  end if;
  return null;
end $function$;
