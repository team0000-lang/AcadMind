create table if not exists public.app_navigation_items (
id text primary key, title text not null, icon_key text not null default 'home', route_key text not null,
sort_order integer not null default 0, enabled boolean not null default true,
created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.ai_tools (
id text primary key, name text not null, description text not null default '', icon_key text not null default 'auto_awesome',
route_key text not null, category text not null default 'Study', sort_order integer not null default 0,
enabled boolean not null default true, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
alter table public.app_navigation_items enable row level security;
alter table public.ai_tools enable row level security;
drop policy if exists app_navigation_select on public.app_navigation_items;
create policy app_navigation_select on public.app_navigation_items for select to authenticated using (true);
drop policy if exists app_navigation_owner_write on public.app_navigation_items;
create policy app_navigation_owner_write on public.app_navigation_items for all to authenticated using (public.is_owner()) with check (public.is_owner());
drop policy if exists ai_tools_select on public.ai_tools;
create policy ai_tools_select on public.ai_tools for select to authenticated using (true);
drop policy if exists ai_tools_owner_write on public.ai_tools;
create policy ai_tools_owner_write on public.ai_tools for all to authenticated using (public.is_owner()) with check (public.is_owner());
grant select on public.app_navigation_items, public.ai_tools to authenticated;
grant insert, update, delete on public.app_navigation_items, public.ai_tools to authenticated;
insert into public.app_navigation_items (id,title,icon_key,route_key,sort_order,enabled) values
('home','Home','home','home',0,true),
('subjects','Subjects','auto_stories','subjects',1,true),
('schedule','Schedule','calendar','schedule',2,true),
('ai_tools','AI Tools','auto_awesome','ai_tools',3,true),
('ai_assistant','AI Assistant','psychology','ai_assistant',4,true),
('profile','Profile','account','profile',5,true)
on conflict (id) do nothing;
insert into public.ai_tools (id,name,description,icon_key,route_key,category,sort_order,enabled) values
('ai_assistant','AI Study Assistant','Ask academic questions and get focused explanations.','psychology','ai_assistant','Study',0,true),
('pdf_analyzer','PDF Analyzer','Analyze course PDFs and ask questions about them.','picture_as_pdf','pdf_analyzer','Documents',1,true),
('summarizer','Smart Summarizer','Turn long study material into structured notes.','summarize','summarizer','Documents',2,true),
('quiz_generator','Quiz Generator','Generate practice questions from your study content.','quiz','quiz_generator','Practice',3,true),
('flashcards','Flashcards','Create fast revision flashcards from your materials.','style','flashcards','Practice',4,true),
('study_planner','Study Planner','Build a practical study plan around your schedule.','event_note','study_planner','Planning',5,true),
('explainer','AI Explainer','Simplify difficult academic concepts.','lightbulb','explainer','Study',6,true),
('analytics','Progress Analytics','Review your learning activity and progress.','analytics','analytics','Analytics',7,true)
on conflict (id) do nothing;