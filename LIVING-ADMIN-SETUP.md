# AUREN Living — attivazione amministratore

Questa guida completa l'attivazione del pannello `/living-admin.html`.

## Stato verificato
- Il progetto Supabase Living è separato da AUREN Management.
- Le tabelle del portale hanno RLS attivo.
- Le policy amministrative esistenti autorizzano il profilo con `profiles.account_type = 'admin'`.
- Il campo `account_type` non è aggiornabile dal normale client autenticato: i permessi di colonna consentono agli utenti autenticati di modificare soltanto `full_name` e `phone`.
- Al controllo del 17 dicembre 2026, il progetto Living non aveva ancora utenti in `auth.users`. Perciò non è stato possibile creare o assegnare un account proprietario da questa integrazione.

## Attivazione (una sola volta)
1. Aprire Supabase Dashboard e selezionare il progetto AUREN Living (`upcgbbwwghaazsqfbwri`).
2. Aprire **Authentication → Users** e invitare l'indirizzo email del proprietario. Completare l'invito e impostare una password personale.
3. Aprire **SQL Editor** nello stesso progetto. Sostituire `OWNER_EMAIL` con l'indirizzo invitato e lanciare:

```sql
insert into public.profiles (id, account_type, full_name)
select id, 'admin', 'AUREN Owner'
from auth.users
where lower(email) = lower('OWNER_EMAIL')
on conflict (id) do update
set account_type = 'admin';
```

4. Accedere a https://aurenliving.it/living-admin.html con quell'email e password.

Non creare altri profili admin. Non abilitare la registrazione pubblica per amministratori. Non inserire mai service-role key o secret key nel browser, in GitHub o in questo repository.

## Piattaforme
- Living: https://aurenliving.it/
- Living Admin: https://aurenliving.it/living-admin.html
- Supabase Living: https://supabase.com/dashboard/project/upcgbbwwghaazsqfbwri
- Management: https://auren-management.vercel.app/
- Management Admin: https://auren-management.vercel.app/admin.html
- Master Control: https://auren-management.vercel.app/master-control.html

Le autenticazioni e i database Living e Management restano separati. Master Control usa la sessione autenticata di Management.
