create extension if not exists pgcrypto;

do $$
begin
  if not exists (
    select 1
    from pg_type
    where typname = 'buddy_assignment_result'
  ) then
    create type buddy_assignment_result as (
      success boolean,
      is_duplicate boolean,
      message text,
      buddy_name text,
      buddy_department text,
      buddy_employee_code text
    );
  end if;
end;
$$;

create table if not exists public.employees (
  id uuid primary key default gen_random_uuid(),
  employee_code text not null unique,
  full_name text not null,
  department text not null check (
    department in ('Creative', 'Sales', 'Finance', 'Marketing', 'Integral Management')
  ),
  assignment_count integer not null default 0 check (assignment_count >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.new_joiners (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  department text not null check (department in ('Creative', 'Sales', 'Finance', 'Marketing', 'Integral Management')),
  assigned_employee_id uuid not null references public.employees(id) on delete restrict,
  created_at timestamptz not null default now()
);

create index if not exists idx_employees_department_active_count
  on public.employees (department, is_active, assignment_count, employee_code);
create index if not exists idx_new_joiners_department on public.new_joiners (department);
create index if not exists idx_new_joiners_assigned_employee on public.new_joiners (assigned_employee_id);

create unique index if not exists uq_joiner_name_department
  on public.new_joiners (lower(btrim(full_name)), department);

insert into public.employees (employee_code, full_name, department, assignment_count, is_active) values
  ('GRP-CR-001','Aarav Mehta','Creative',0,true),
  ('GRP-CR-002','Ananya Iyer','Creative',0,true),
  ('GRP-CR-003','Dev Patel','Creative',0,true),
  ('GRP-CR-004','Ishita Sharma','Creative',0,true),
  ('GRP-CR-005','Kabir Nair','Creative',0,true),
  ('GRP-CR-006','Myra Kapoor','Creative',0,true),
  ('GRP-CR-007','Nikhil Rao','Creative',0,true),
  ('GRP-CR-008','Rhea Malhotra','Creative',0,true),
  ('GRP-CR-009','Siddharth Bose','Creative',0,true),
  ('GRP-CR-010','Tara Menon','Creative',0,true),
  ('GRP-SA-001','Arjun Verma','Sales',0,true),
  ('GRP-SA-002','Bhavna Singh','Sales',0,true),
  ('GRP-SA-003','Dhruv Khanna','Sales',0,true),
  ('GRP-SA-004','Kavya Bansal','Sales',0,true),
  ('GRP-SA-005','Manav Gupta','Sales',0,true),
  ('GRP-SA-006','Pooja Jain','Sales',0,true),
  ('GRP-SA-007','Rahul Deshmukh','Sales',0,true),
  ('GRP-SA-008','Sakshi Reddy','Sales',0,true),
  ('GRP-SA-009','Varun Sethi','Sales',0,true),
  ('GRP-SA-010','Zoya Khan','Sales',0,true),
  ('GRP-FI-001','Aditya Kulkarni','Finance',0,true),
  ('GRP-FI-002','Aditi Joshi','Finance',0,true),
  ('GRP-FI-003','Harsh Agarwal','Finance',0,true),
  ('GRP-FI-004','Meera Shah','Finance',0,true),
  ('GRP-FI-005','Pranav Mishra','Finance',0,true),
  ('GRP-FI-006','Riya Chatterjee','Finance',0,true),
  ('GRP-FI-007','Samarth Jain','Finance',0,true),
  ('GRP-FI-008','Sneha Pillai','Finance',0,true),
  ('GRP-FI-009','Vikram Choudhury','Finance',0,true),
  ('GRP-FI-010','Yamini Saxena','Finance',0,true),
  ('GRP-MA-001','Aisha Qureshi','Marketing',0,true),
  ('GRP-MA-002','Anand Rao','Marketing',0,true),
  ('GRP-MA-003','Diya Arora','Marketing',0,true),
  ('GRP-MA-004','Karan Thakur','Marketing',0,true),
  ('GRP-MA-005','Lavanya Iyer','Marketing',0,true),
  ('GRP-MA-006','Neel Ghosh','Marketing',0,true),
  ('GRP-MA-007','Nisha Nanda','Marketing',0,true),
  ('GRP-MA-008','Rohan Kapoor','Marketing',0,true),
  ('GRP-MA-009','Shruti Das','Marketing',0,true),
  ('GRP-MA-010','Yash Malhotra','Marketing',0,true),
  ('GRP-IM-001','Akash Pandey','Integral Management',0,true),
  ('GRP-IM-002','Anusha Rangan','Integral Management',0,true),
  ('GRP-IM-003','Gaurav Sehgal','Integral Management',0,true),
  ('GRP-IM-004','Janhvi Bhatt','Integral Management',0,true),
  ('GRP-IM-005','Manish Tripathi','Integral Management',0,true),
  ('GRP-IM-006','Neha Srivastava','Integral Management',0,true),
  ('GRP-IM-007','Ritesh Kumar','Integral Management',0,true),
  ('GRP-IM-008','Shreya Mukherjee','Integral Management',0,true),
  ('GRP-IM-009','Tanvi Oberoi','Integral Management',0,true),
  ('GRP-IM-010','Vivek Narang','Integral Management',0,true)
on conflict (employee_code) do update set
  full_name = excluded.full_name,
  department = excluded.department,
  is_active = excluded.is_active;

create or replace function public.assign_buddy(
  p_full_name text,
  p_department text
)
returns setof buddy_assignment_result
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_name text;
  v_existing public.new_joiners%rowtype;
  v_employee public.employees%rowtype;
  v_joiner_id uuid;
begin
  v_name := btrim(p_full_name);

  if length(v_name) < 2 then
    return query select false, false, 'Please enter your full name.', null::text, null::text, null::text;
    return;
  end if;

  if p_department is null or p_department not in ('Creative','Sales','Finance','Marketing','Integral Management') then
    return query select false, false, 'Please select a valid department.', null::text, null::text, null::text;
    return;
  end if;

  select * into v_existing
  from public.new_joiners
  where lower(btrim(full_name)) = lower(v_name)
    and department = p_department
  limit 1;

  if found then
    select e.full_name, e.department, e.employee_code
      into v_employee.full_name, v_employee.department, v_employee.employee_code
    from public.employees e
    where e.id = v_existing.assigned_employee_id;

    return query select false, true,
      'You are already registered. Please use your existing buddy below.',
      v_employee.full_name, v_employee.department, v_employee.employee_code;
    return;
  end if;

  select * into v_employee
  from public.employees
  where department = p_department
    and is_active = true
  order by assignment_count asc, employee_code asc, id asc
  for update;

  if not found then
    return query select false, false,
      'No active buddy is available in this department right now.',
      null::text, null::text, null::text;
    return;
  end if;

  insert into public.new_joiners (full_name, department, assigned_employee_id)
  values (v_name, p_department, v_employee.id)
  on conflict do nothing
  returning id into v_joiner_id;

  if v_joiner_id is null then
    select e.full_name, e.department, e.employee_code
      into v_employee.full_name, v_employee.department, v_employee.employee_code
    from public.new_joiners j
    join public.employees e on e.id = j.assigned_employee_id
    where lower(btrim(j.full_name)) = lower(v_name)
      and j.department = p_department
    limit 1;

    return query select false, true,
      'You are already registered. Please use your existing buddy below.',
      v_employee.full_name, v_employee.department, v_employee.employee_code;
    return;
  end if;

  update public.employees
  set assignment_count = assignment_count + 1
  where id = v_employee.id;

  return query select true, false,
    'Buddy assigned successfully.',
    v_employee.full_name, v_employee.department, v_employee.employee_code;
end;
$$;

alter table public.employees enable row level security;
alter table public.new_joiners enable row level security;

revoke all on table public.employees from anon, authenticated;
revoke all on table public.new_joiners from anon, authenticated;
revoke all on function public.assign_buddy(text, text) from public;
grant execute on function public.assign_buddy(text, text) to anon, authenticated;
