analyze;
explain (analyze, buffers)
select
    title,
    stock_quantity
from books
where stock_quantity < 5
order by stock_quantity, title;
create index idx_books_stock_title
    on books (stock_quantity, title);

select indexname, indexdef
from pg_indexes
where tablename = 'books';

-- Запрос №2. Оптимизация поиска покупателей
-- по дате регистрации.

-- 1. План до создания индекса
explain (analyze, buffers)
select first_name, last_name, email, registration_date
from customers
where registration_date >= '2025-12-01'
    and registration_date < '2026-01-01'
order by registration_date;

-- 2. Создание индекса
create index idx_customers_registration_date
    on customers (registration_date);

-- 3. Обновление статистики
analyze customers;

-- 4. План после создания индекса
explain (analyze, buffers)
select first_name, last_name, email, registration_date
from customers
where registration_date >= '2025-12-01'
    and registration_date < '2026-01-01'
order by registration_date;

-- План до создания индекса
explain (analyze, buffers)
select title, page_count
from books
order by page_count desc, book_id
limit 5;

-- Создание индекса
create index idx_books_page_count
    on books (page_count desc, book_id);

-- Обновление статистики
analyze books;

-- План после создания индекса
explain (analyze, buffers)
select title, page_count
from books
order by page_count desc, book_id
limit 5;

explain (analyze, buffers)
select status, count(*) as order_count
from orders
group by status
order by order_count desc;

-- ============================================
-- Запрос №5. Каталог книг с авторами
-- и категориями
-- ============================================

-- 1. План до создания индекса
explain (analyze, buffers)
select b.title, a.first_name, a.last_name, c.category_name
from books b
join authors a on b.author_id = a.author_id
join categories c on b.category_id = c.category_id
order by b.title, b.book_id;

-- 2. Создание индекса
create index if not exists idx_books_title
    on books (title, book_id);

-- 3. Обновление статистики
analyze books;

-- 4. План после создания индекса
explain (analyze, buffers)
select b.title, a.first_name, a.last_name, c.category_name
from books b
join authors a on b.author_id = a.author_id
join categories c on b.category_id = c.category_id
order by b.title, b.book_id;


-- ============================================
-- Запрос №6. Количество заказов
-- каждого покупателя
-- ============================================

-- 1. План до создания индекса
explain (analyze, buffers)
select c.customer_id, c.first_name, c.last_name,
    count(o.order_id) as order_count
from customers c
left join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.first_name, c.last_name
order by order_count desc, c.customer_id;

-- 2. Создание индекса
create index if not exists idx_orders_customer_id
    on orders (customer_id);

-- 3. Обновление статистики
analyze orders;

-- 4. План после создания индекса
explain (analyze, buffers)
select c.customer_id, c.first_name, c.last_name,
    count(o.order_id) as order_count
from customers c
left join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.first_name, c.last_name
order by order_count desc, c.customer_id;


-- ============================================
-- Запрос №7. Выручка по категориям книг
-- ============================================

-- 1. План до создания индекса
explain (analyze, buffers)
select c.category_name,
    sum(oi.quantity * oi.unit_price) as revenue
from categories c
join books b on c.category_id = b.category_id
join order_items oi on b.book_id = oi.book_id
join orders o on oi.order_id = o.order_id
where o.status = 'completed'
group by c.category_id, c.category_name
order by revenue desc, c.category_name;

-- 2. Создание индекса
create index if not exists idx_order_items_book_id
    on order_items (book_id);

-- 3. Обновление статистики
analyze order_items;

-- 4. План после создания индекса
explain (analyze, buffers)
select c.category_name,
    sum(oi.quantity * oi.unit_price) as revenue
from categories c
join books b on c.category_id = b.category_id
join order_items oi on b.book_id = oi.book_id
join orders o on oi.order_id = o.order_id
where o.status = 'completed'
group by c.category_id, c.category_name
order by revenue desc, c.category_name;


-- ============================================
-- Итоговая проверка всех индексов
-- ============================================

select tablename, indexname, indexdef
from pg_indexes
where schemaname = 'public'
order by tablename, indexname;