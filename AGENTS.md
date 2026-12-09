<!-- LOVABLE:BEGIN -->
> [!IMPORTANT]
> This project is connected to [Lovable](https://lovable.dev). Avoid rewriting
> published git history — force pushing, or rebasing/amending/squashing commits
> that are already pushed — as it rewrites history on Lovable's side and the
> user will likely lose their project history.
>
> Commits you push to the connected branch sync back to Lovable and show up in
> the editor, so keep the branch in a working state.
<!-- LOVABLE:END -->

- Passage-based rewards are redeemed atomically by a points_history insert trigger, with customer row locking; this covers counter QR, merchant, employee and assistant writes without duplicating reward logic. Amount-based rewards retain their existing behavior.
- Invalidate both points and rewards after adding points because the database may redeem a reward in the same operation.
