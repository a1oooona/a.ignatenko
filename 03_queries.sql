-- ПРОСТЫЕ ЗАПРОСЫ

-- 1. Вывести книги, которых осталось менее пяти экземпляров, по возрастанию остатка.
select title, stock_quantity
from books
where stock_quantity < 5
order by stock_quantity, title;

-- 2. Вывести покупателей, зарегистрированных в декабре 2025 года.
select first_name, last_name, email, registration_date
from customers
where registration_date >= '2025-12-01'
    and registration_date < '2026-01-01'
order by registration_date;

-- 3. Вывести пять книг с наибольшим количеством страниц.
select title, page_count
from books
order by page_count desc, book_id
limit 5;

-- 4. Подсчитать количество заказов по каждому статусу.
select status, count(*) as order_count
from orders
group by status
order by order_count desc;

-- СРЕДНИЕ ЗАПРОСЫ

-- 5. Вывести каталог книг с именами авторов и названиями категорий.
select b.title, a.first_name, a.last_name, c.category_name
from books b
join authors a on b.author_id = a.author_id
join categories c on b.category_id = c.category_id
order by b.title, b.book_id;

-- 6. Подсчитать количество заказов каждого покупателя, включая покупателей без заказов.
select c.customer_id, c.first_name, c.last_name,
    count(o.order_id) as order_count
from customers c
left join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.first_name, c.last_name
order by order_count desc, c.customer_id;

-- 7. Рассчитать выручку по категориям книг только по завершённым заказам.
select c.category_name, sum(oi.quantity * oi.unit_price) as revenue
from categories c
join books b on c.category_id = b.category_id
join order_items oi on b.book_id = oi.book_id
join orders o on oi.order_id = o.order_id
where o.status = 'completed'
group by c.category_id, c.category_name
order by revenue desc, c.category_name;

-- СЛОЖНЫЕ ЗАПРОСЫ

-- 8. Найти авторов с максимальным количеством проданных экземпляров книг.
-- При одинаковом максимуме вывести всех таких авторов.
with author_sales as (
    select a.author_id, a.first_name, a.last_name,
        sum(oi.quantity) as sold_quantity
    from authors a
    join books b on a.author_id = b.author_id
    join order_items oi on b.book_id = oi.book_id
    join orders o on oi.order_id = o.order_id
    where o.status = 'completed'
    group by a.author_id, a.first_name, a.last_name
), max_sales as (
    select max(sold_quantity) as max_quantity
    from author_sales
)
select a.first_name, a.last_name, a.sold_quantity
from author_sales a
join max_sales m on a.sold_quantity = m.max_quantity
order by a.author_id;

-- 9. Найти покупателей, средняя стоимость завершённого заказа которых
-- выше средней стоимости завершённого заказа по всему магазину.
with order_totals as (
    select o.order_id, o.customer_id,
        sum(oi.quantity * oi.unit_price) as order_total
    from orders o
    join order_items oi on o.order_id = oi.order_id
    where o.status = 'completed'
    group by o.order_id, o.customer_id
), customer_avg as (
    select customer_id, avg(order_total) as avg_order_total
    from order_totals
    group by customer_id
), store_avg as (
    select avg(order_total) as avg_order_total
    from order_totals
)
select c.customer_id, c.first_name, c.last_name,
    round(ca.avg_order_total, 2) as customer_avg,
    round(sa.avg_order_total, 2) as store_avg
from customers c
join customer_avg ca on c.customer_id = ca.customer_id
join store_avg sa on ca.avg_order_total > sa.avg_order_total
order by ca.avg_order_total desc, c.customer_id;

-- 10. Рассчитать процент изменения текущей каталожной цены книги
-- относительно её первой зарегистрированной цены.
with first_dates as (
    select book_id, min(lower(valid_period)) as first_date
    from book_prices
    group by book_id
)
select b.title, p1.price as initial_price, p2.price as current_price,
    round((p2.price - p1.price) * 100 / p1.price, 2) as price_change_pct
from books b
join first_dates f on b.book_id = f.book_id
join book_prices p1 on b.book_id = p1.book_id
    and lower(p1.valid_period) = f.first_date
join book_prices p2 on b.book_id = p2.book_id
    and p2.valid_period @> current_date
order by price_change_pct desc, b.book_id;
