alter table public.ai_tools add column if not exists show_on_home boolean not null default false;
alter table public.ai_tools add column if not exists home_sort_order integer not null default 0;
update public.ai_tools set show_on_home = true, home_sort_order = sort_order where id in ('ai_assistant','pdf_analyzer','summarizer','quiz_generator') and show_on_home = false;