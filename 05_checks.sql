select
    conrelid::regclass as table_name,
    conname as constraint_name,
    case contype
        when 'p' then 'PRIMARY KEY'
        when 'f' then 'FOREIGN KEY'
        when 'u' then 'UNIQUE'
        when 'c' then 'CHECK'
        when 'x' then 'EXCLUDE'
        when 'n' then 'NOT NULL'
    end as constraint_type,
    pg_get_constraintdef(oid) as definition
from pg_constraint
where connamespace = 'public'::regnamespace
    and contype in ('p', 'f', 'u', 'c', 'x', 'n')
order by table_name, constraint_type;

select current_database();