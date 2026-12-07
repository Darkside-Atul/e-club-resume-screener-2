begin;

grant update (name, student_id) on public.profiles to authenticated;

drop policy if exists profile_update on public.profiles;
create policy profile_update on public.profiles for update to authenticated
using (
  id = auth.uid() and (
    private.has_role('reviewer'::public.account_role)
    or private.has_role('applicant'::public.account_role)
  )
)
with check (
  id = auth.uid() and (
    private.has_role('reviewer'::public.account_role)
    or private.has_role('applicant'::public.account_role)
  )
);

drop policy if exists project_read on public.projects;
create policy project_read on public.projects for select to authenticated using (
  private.owns_project(id) or (
    private.has_role('applicant'::public.account_role) and (
      (status = 'published' and deadline > now()) or private.applied_to(id)
    )
  )
);

drop policy if exists application_read on public.applications;
create policy application_read on public.applications for select to authenticated using (
  (private.has_role('applicant'::public.account_role) and user_id = auth.uid())
  or private.owns_project(project_id)
);

commit;
