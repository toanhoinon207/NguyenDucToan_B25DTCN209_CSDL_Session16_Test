create database viettel;
use viettel;

create table Customers(
	customer_id varchar(10) primary key,
    full_name varchar(100) not null,
    phone_number varchar(15) not null unique,
	email varchar(50) not null unique,
    register_date date default (current_date)
);

create table Internet_Packages(
	package_id varchar(10) primary key,
    package_name varchar(50) not null,
    max_speed int not null check (max_speed > 0),
    monthly_fee int not null
);

create table Subscriptions(
	subscription_id varchar(10) primary key,
    customer_id varchar(10) not null,
    package_id varchar(10) not null,
    start_date date not null,
    end_date date not null,
    status enum('Active', 'Expired', 'Cancelled') not null,
    foreign key (customer_id) references Customers(customer_id),
    foreign key (package_id) references Internet_Packages(package_id)
);

create table Support_Tickets(
	ticket_id varchar(10) primary key,
    subscription_id varchar(10) not null,
    created_date date not null,
    issue_content varchar(150) not null,
    status enum('Pending', 'Resolved', 'Rejected') not null,
	foreign key (subscription_id) references Subscriptions(subscription_id)
);

create table Ticket_Processing_Log(
	log_id varchar(10) primary key,
    ticket_id varchar(10) not null,
    action_detail varchar(150) not null,
    recorded_at datetime not null,
    processor varchar(15) not null,
	foreign key (ticket_id) references Support_Tickets(ticket_id)
);

insert into Customers(customer_id, full_name, phone_number, email, register_date)
values
	('C001', 'Nguyen Minh Quan', '0901112233', 'quan.nm@gmail.com', '2024-01-10'),
    ('C002', 'Tran Bao Chau', '0988777666', 'chau.tb@yahoo.com', '2024-04-15'),
    ('C003', 'Le Hoang Kiet', '0903334455', 'kiet.lh@gmail.com', '2025-03-20'),
    ('C004', 'Pham Gia Bao', '0355556677', 'bao.pg@outlook.com', '2025-09-01'),
    ('C005', 'Hoang Minh Thu', '0779998811', 'thu.hm@gmail.com', '2026-02-01');

insert into Internet_Packages(package_id, package_name, max_speed, monthly_fee)
values
	('PKG01', 'Fiber Basic', 100, 250000),
    ('PKG02', 'Fiber Premium', 300, 500000),
    ('PKG03', 'Fiber Business', 500, 1200000),
    ('PKG04', 'Gaming Ultra', 1000, 2000000),
    ('PKG05', 'Home Economy', 50, 180000);
    
insert into Subscriptions(subscription_id, customer_id, package_id, start_date, end_date, status)
values
	('SUB101', 'C001', 'PKG01', '2024-01-10', '2025-01-10', 'Expired'),
    ('SUB102', 'C002', 'PKG02', '2024-04-15', '2026-04-15', 'Active'),
    ('SUB103', 'C003', 'PKG03', '2025-03-20', '2027-03-20', 'Active'),
    ('SUB104', 'C004', 'PKG05', '2025-09-01', '2026-09-01', 'Active'),
    ('SUB105', 'C005', 'PKG04', '2026-02-01', '2027-02-01', 'Active');
    
insert into Support_Tickets(ticket_id, subscription_id, created_date, issue_content, status)
values
	('TIC901', 'SUB102', '2024-06-01', 'Mat ket noi internet', 'Resolved'),
    ('TIC902', 'SUB103', '2025-05-10', 'Mang cham vao buoi toi', 'Pending'),
    ('TIC903', 'SUB101', '2024-11-15', 'Loi modem wifi', 'Resolved'),
    ('TIC904', 'SUB104', '2025-12-20', 'Khong vao duoc mang', 'Rejected'),
    ('TIC905', 'SUB105', '2026-03-05', 'Yeu cau nang cap modem', 'Pending');
    
insert into Ticket_Processing_Log(log_id, ticket_id, action_detail, recorded_at, processor)
values
	('L001', 'TIC901', 'Da kiem tra duong truyen', '2024-06-01 09:00', 'Staff_01'),
    ('L002', 'TIC901', 'Hoan tat sua loi internet', '2024-06-01 14:00', 'Staff_01'),
    ('L003', 'TIC902', 'Dang xu ly toc do mang', '2025-05-11 10:30', 'Staff_02'),
    ('L004', 'TIC904', 'Tu choi ho tro do loi khach hang', '2025-12-21 15:00', 'Staff_03'),
    ('L005', 'TIC905', 'Da tiep nhan yeu cau nang cap', '2026-03-05 16:30', 'Staff_04');
    
update Internet_Packages
set monthly_fee = monthly_fee * 1.1
where max_speed > 300;

delete from Ticket_Processing_Log
where date(recorded_at) < '2025-01-01';

-- PHẦN 2:
-- 1. Liệt kê thông tin các đăng ký có trạng thái 'Active' và có ngày kết thúc trong năm 2027.
select * from Subscriptions
where status = 'Active'
	and year(end_date) = '2027';

-- 2. Lấy thông tin khách hàng (Họ tên, Email) có tên chứa chữ 'Hoang' và đăng ký dịch vụ từ năm 2025 trở lại đây.
select full_name, email
from Customers
where full_name like '%Hoang%'
	and year(register_date) >= '2025';

-- 3. Sắp xếp Monthly_Fee giảm dần, bỏ qua bản ghi đầu tiên, lấy 3 bản ghi tiếp theo.
select * from Internet_Packages
order by monthly_fee desc
limit 3 offset 1;

-- PHẦN 3:
-- 1. Sử dụng LEFT JOIN để hiển thị cả khách hàng chưa có yêu cầu hỗ trợ
select c.full_name, i.package_name, s.start_date, st.issue_content
from Customers c
left join Subscriptions s on s.customer_id = c.customer_id
left join Internet_Packages i on i.package_id = s.package_id
left join Support_Tickets st on st.subscription_id = s.subscription_id;

-- 2. Thống kê số lượng yêu cầu hỗ trợ đã xử lý thành công ('Resolved') cho từng khách hàng. Chỉ hiện những khách hàng có số lượng yêu cầu >= 1.
select c.full_name, count(*) total_success
from Customers c
join Subscriptions s on s.customer_id = c.customer_id
join Support_Tickets st on st.subscription_id = s.subscription_id
where st.status = 'Resolved'
group by c.customer_id
having total_success >= 1;

-- 3. Tìm gói cước có số lượng khách hàng đăng ký nhiều nhất.
select i.package_id, i.package_name, count(s.subscription_id) total_customer
from Internet_Packages i
join Subscriptions s on s.package_id = i.package_id
group by i.package_id
order by total_customer desc
limit 1;

-- PHẦN 4:
-- 1. Tạo Composite Index tên idx_subscription_status_date trên bảng Subscriptions cho hai cột: status, start_date
create index idx_subscription_status_date 
on Subscriptions(status, start_date);

-- 2. Tạo View tên vw_customer_package_summary hiển thị: Tên khách hàng, Số lượng gói đang sử dụng, Tổng tiền cước hàng tháng cần thanh toán
create view vw_customer_package_summary as
select c.full_name, count(s.subscription_id) total_package, sum(i.monthly_fee) total_monthly_fee
from Customers c
join Subscriptions s on s.customer_id = c.customer_id
join Internet_Packages i on i.package_id = s.package_id
where s.status = 'Active'
group by c.customer_id;

-- PHẦN 5:
-- 1. Viết Trigger trg_after_ticket_resolved. Khi một yêu cầu hỗ trợ chuyển trạng thái sang 'Resolved', tự động thêm một dòng vào Ticket_Processing_Log với nội dung: Issue resolved successfully
delimiter //
create trigger trg_after_ticket_resolved
after update on Support_Tickets
for each row
begin
	if old.status <> 'Resolved' and new.status = 'Resolved' then
		insert into Ticket_Processing_Log(log_id, ticket_id, action_detail, recorded_at, processor)
        values (concat('L', floor(rand() * 1000)), new.ticket_id, 'Issue resolved successfully', now(), 'System');
	end if;
end //
delimiter ;

-- 2. Viết Trigger ngăn chặn việc xóa đăng ký dịch vụ nếu trạng thái đăng ký đang là 'Active'.
delimiter //
create trigger trg_before_delete_subscriptions
before delete on Subscriptions
for each row
begin
	if old.status = 'Active' then
		signal sqlstate '45000'
        set message_text = 'Không thể xóa đăng ký dịch vụ đang Active!';
	end if;
end //
delimiter ;

-- PHẦN 6:
-- 1. Viết Procedure sp_check_package_speed. Nhận vào package_id, trả về OUT message: 'High Speed' nếu tốc độ mạng >= 500, 'Normal Speed' nếu tốc độ mạng < 500
delimiter //
create procedure sp_check_package_speed(
	in p_package_id varchar(10),
    out message text
)
begin
	declare v_max_speed int;
    
    select max_speed into v_max_speed
    from Internet_Packages
    where package_id = p_package_id;
    
	if v_max_speed >= 500 then
		set message = 'High Speed';
	else 
		set message = 'Normal Speed';
	end if;
end //
delimiter ;

-- 2. Viết Procedure sp_cancel_subscription để hủy một đăng ký dịch vụ.
delimiter //
create procedure sp_cancel_subscription(
	in p_subscription_id varchar(10),
    in p_ticket_id varchar(10),
    out message text
)
begin
	declare v_subscription_count int;
    
    declare exit handler for sqlexception
    begin
		rollback;
        set message = 'Failed';
	end;
    
    select count(*) into v_subscription_count
    from Subscriptions
    where subscription_id = p_subscription_id;
    
    if v_subscription_count = 0 then
		set message = 'Subscription not found';
	else 
		select count(*) into v_subscription_count
		from Support_Tickets
		where subscription_id = p_subscription_id
			and ticket_id = p_ticket_id;
		
        if v_subscription_count = 0 then
			set message = 'Invalid ticket for subscription';
		else
			start transaction;
			
            update Subscriptions
            set status = 'Cancelled'
            where subscription_id = p_subscription_id
				and status <> 'Cancelled';
            
            insert into ticket_processing_log(log_id, ticket_id, action_detail, recorded_at, processor)
            values (concat('L', floor(rand() * 1000)), p_ticket_id, 'Customer requested cancellation', now(), 'System');
			
            commit;
            set message = 'Cancelled successfully';
		end if;
	end if;
end //
delimiter ;
