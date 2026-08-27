-- Este arquivo não insere dados operacionais automaticamente.
-- A calculadora deve receber cotações, peças e insumos reais pela interface ou pela rotina de migração.

-- Depois de criar o primeiro usuário em Authentication > Users, torne-o admin:
-- insert into public.app_user_roles (user_id, role)
-- values ('COLE_AQUI_O_ID_DO_USUARIO', 'admin')
-- on conflict (user_id) do update set role = excluded.role;
