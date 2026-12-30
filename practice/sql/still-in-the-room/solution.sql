select
  count(distinct u.user_id) as active_accounts
from
  users u
join user_segment_memberships as us
on
  u.user_id = us.user_id
where
  u.account_status = 'active'
and
 us.valid_to is null;
