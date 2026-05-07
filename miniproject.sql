create database social_network_ss12;
use social_network_ss12;

create table users(
    user_id int primary key auto_increment,
    username varchar(50) unique not null,
    password varchar(255) not null,
    email varchar(100) unique not null,
    created_at datetime default current_timestamp
);

create table posts(
    post_id int primary key auto_increment,
    user_id int,
    content text not null,
    created_at datetime default current_timestamp,
    is_deleted boolean default false,
    foreign key (user_id)
    references users(user_id)
    on delete cascade
);

create table friends(
    user_id int,
    friend_id int,
    status varchar(20)
    check(status in ('pending','accepted')),
    primary key(user_id, friend_id),
    foreign key(user_id)
    references users(user_id)
    on delete cascade,
    foreign key(friend_id)
    references users(user_id)
    on delete cascade,
    check(user_id != friend_id)
);

create table comments(
    comment_id int primary key auto_increment,
    post_id int,
    user_id int,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key(post_id)
    references posts(post_id)
    on delete cascade,
    foreign key(user_id)
    references users(user_id)
    on delete cascade
);

create table likes(
    user_id int,
    post_id int,
    primary key(user_id, post_id),
    foreign key(user_id)
    references users(user_id)
    on delete cascade,
    foreign key(post_id)
    references posts(post_id)
    on delete cascade
);

create index idx_posts_created_at
on posts(created_at);
-- Toàn vẹn tham chiếu
-- Tất cả khóa ngoại đều dùng
-- on delete cascade
-- Ý nghĩa
-- Khi dữ liệu cha bị xóa
-- dữ liệu con liên quan cũng bị xóa theo

-- Ví dụ
-- Xóa user thì:
-- bài viết bị xóa
-- bình luận bị xóa
-- lượt thích bị xóa
-- quan hệ bạn bè bị xóa

-- Điều này giúp:
-- tránh dữ liệu rác
-- đảm bảo tính toàn vẹn dữ liệu

-- Mock Data

insert into users(username, password, email)
values
('Vu Anh Duc', '123', 'vuanhduc@gmail.com'),
('Nguyen Hai Duong', '123', 'haiduong@gmail.com'),
('Minh Hieu', '123', 'minhhieu@gmail.com');

insert into posts(user_id, content)
values
(1, 'Hello world'),
(2, 'My first post'),
(3, 'Good morning');

insert into likes(user_id, post_id)
values
(2, 1),
(3, 1),
(1, 2);

insert into comments(user_id, post_id, content)
values
(2, 1, 'Nice'),
(3, 1, 'Great'),
(1, 2, 'Cool');

insert into friends(user_id, friend_id, status)
values
(1, 2, 'accepted'),
(1, 3, 'accepted'),
(2, 3, 'pending');

-- View hồ sơ người dùng an toàn
create view view_user_info as
select
    user_id,
    username,
    email,
    created_at
from users;

select * from view_user_info;

-- View thống kê bài viết
create view view_post_statistics as
select
    p.post_id,
    u.username,
    p.content,

    count(distinct l.user_id) as total_likes,
    count(distinct c.comment_id) as total_comments,

    p.created_at

from posts p

left join users u
on p.user_id = u.user_id

left join likes l
on p.post_id = l.post_id

left join comments c
on p.post_id = c.post_id


where p.is_deleted = false

group by
    p.post_id,
    u.username,
    p.content,
    p.created_at;


select * from view_post_statistics;


-- Procedure thêm user
delimiter $$

create procedure sp_add_user(
    in p_username varchar(50),
    in p_password varchar(255),
    in p_email varchar(100)
)
begin

    -- Kiểm tra email tồn tại

    if exists(
        select 1
        from users
        where email = p_email
    ) then

        select 'Email đã được sử dụng' as message;

    else

        insert into users(username, password, email)
        values(p_username, p_password, p_email);

        select 'Đăng ký thành công' as message;

    end if;

end $$

delimiter ;

-- Test

call sp_add_user(
    'Nguyen Van A',
    '123456',
    'vana@gmail.com'
);

-- CHỨC NĂNG 4
-- Procedure tạo bài viết

delimiter $$

create procedure sp_create_post(
    in p_user_id int,
    in p_content text,
    out p_new_post_id int
)
begin

    insert into posts(user_id, content)
    values(p_user_id, p_content);
	set p_new_post_id = last_insert_id();

end $$

delimiter ;

set @new_id = 0;

call sp_create_post(
    1,
    'New post from procedure',
    @new_id
);

select @new_id;

-- Procedure lấy danh sách bạn bè phân trang
delimiter $$

create procedure sp_get_friends(
    in p_user_id int,
    in p_limit int,
    in p_offset int
)
begin
    select
        u.user_id,
        u.username,
        u.email
    from friends f
    join users u
    on f.friend_id = u.user_id
    where
        f.user_id = p_user_id
        and f.status = 'accepted'
    limit p_limit
    offset p_offset;
end $$
delimiter ;

call sp_get_friends(1, 10, 0);