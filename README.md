Base de datos para back_core

-- comando usado para crear backup con data
sudo -u postgres pg_dump projects_repository > projects_repository.sql

-- Solo estructura
sudo -u postgres pg_dump -s projects_repository > database/schema.sql
