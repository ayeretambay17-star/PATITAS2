create extension if not exists pgcrypto;

create table public.clientes (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  dni text not null unique,
  telefono text not null,
  email text,
  direccion text,
  created_at timestamptz not null default now()
);

create table public.mascotas (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  especie text not null check (especie in ('Perro', 'Gato', 'Ave', 'Conejo', 'Otro')),
  raza text,
  sexo text not null check (sexo in ('Hembra', 'Macho')),
  edad text,
  cliente_id uuid not null references public.clientes(id) on delete restrict,
  created_at timestamptz not null default now()
);

create table public.productos (
  id uuid primary key default gen_random_uuid(),
  codigo text not null unique,
  nombre text not null,
  categoria text not null check (categoria in ('Alimentos', 'Medicamentos', 'Higiene', 'Accesorios', 'Otros')),
  marca text,
  precio numeric(12, 2) not null check (precio >= 0),
  stock integer not null default 0 check (stock >= 0),
  minimo integer not null default 0 check (minimo >= 0),
  vencimiento date,
  created_at timestamptz not null default now()
);

create table public.ventas (
  id uuid primary key default gen_random_uuid(),
  fecha timestamptz not null default now(),
  cliente_id uuid not null references public.clientes(id) on delete restrict,
  producto_id uuid not null references public.productos(id) on delete restrict,
  cantidad integer not null check (cantidad > 0),
  precio_unitario numeric(12, 2) not null check (precio_unitario >= 0),
  total numeric(12, 2) not null check (total >= 0),
  created_at timestamptz not null default now()
);

grant usage on schema public to authenticated;
revoke all on public.clientes, public.mascotas, public.productos, public.ventas from public, anon, authenticated;
grant select, insert, update, delete on public.clientes to authenticated;
grant select, insert, update, delete on public.mascotas to authenticated;
grant select, insert, update, delete on public.productos to authenticated;
grant select on public.ventas to authenticated;

alter table public.clientes enable row level security;
alter table public.mascotas enable row level security;
alter table public.productos enable row level security;
alter table public.ventas enable row level security;

create policy "Acceso de usuarios autenticados a clientes"
  on public.clientes for all to authenticated
  using (auth.uid() is not null)
  with check (auth.uid() is not null);

create policy "Acceso de usuarios autenticados a mascotas"
  on public.mascotas for all to authenticated
  using (auth.uid() is not null)
  with check (auth.uid() is not null);

create policy "Acceso de usuarios autenticados a productos"
  on public.productos for all to authenticated
  using (auth.uid() is not null)
  with check (auth.uid() is not null);

create policy "Lectura de ventas para usuarios autenticados"
  on public.ventas for select to authenticated
  using (auth.uid() is not null);

create or replace function public.agregar_stock(
  p_producto_id uuid,
  p_cantidad integer
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception using message = 'Se requiere iniciar sesión.';
  end if;

  if p_cantidad is null or p_cantidad <= 0 then
    raise exception using message = 'La cantidad debe ser mayor que cero.';
  end if;

  update public.productos
  set stock = stock + p_cantidad
  where id = p_producto_id;

  if not found then
    raise exception using message = 'No se encontró el producto.';
  end if;
end;
$$;

create or replace function public.registrar_venta(
  p_cliente_id uuid,
  p_producto_id uuid,
  p_cantidad integer
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_precio numeric(12, 2);
  v_venta_id uuid;
begin
  if auth.uid() is null then
    raise exception using message = 'Se requiere iniciar sesión.';
  end if;

  if p_cantidad is null or p_cantidad <= 0 then
    raise exception using message = 'La cantidad debe ser mayor que cero.';
  end if;

  update public.productos
  set stock = stock - p_cantidad
  where id = p_producto_id and stock >= p_cantidad
  returning precio into v_precio;

  if not found then
    raise exception using message = 'No hay stock suficiente o el producto no existe.';
  end if;

  insert into public.ventas (
    cliente_id,
    producto_id,
    cantidad,
    precio_unitario,
    total
  )
  values (
    p_cliente_id,
    p_producto_id,
    p_cantidad,
    v_precio,
    v_precio * p_cantidad
  )
  returning id into v_venta_id;

  return v_venta_id;
end;
$$;

revoke all on function public.agregar_stock(uuid, integer) from public, anon;
revoke all on function public.registrar_venta(uuid, uuid, integer) from public, anon;
grant execute on function public.agregar_stock(uuid, integer) to authenticated;
grant execute on function public.registrar_venta(uuid, uuid, integer) to authenticated;
