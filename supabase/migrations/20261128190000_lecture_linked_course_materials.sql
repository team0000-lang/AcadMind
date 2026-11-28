-- Attach course materials to a specific lecture while keeping existing subject-wide folders.
alter table public.drive_folders
  add column if not exists lecture_id uuid
  references public.lectures(id) on delete set null;

create index if not exists drive_folders_lecture_idx
  on public.drive_folders(subject_id, lecture_id, display_order)
  where is_active and deleted_at is null;
