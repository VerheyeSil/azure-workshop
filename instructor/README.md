# Instructor setup

Everything the trainees need is created here, from your own account (Owner of the subscription).

## 1. One-time preparation

- [ ] Subscription upgraded to pay-as-you-go (Basic support, free)
- [ ] Budget with e-mail alerts in Cost Management (budgets only alert, they don't stop spending)
- [ ] `az login` with your own account, `az account show` shows the right subscription

- [ ] Container Apps works in your region (tested 6 Dec in North Europe). App Service is not used: new
      subscriptions can have an App Service limit of 0 that only a support request lifts.

## 2. Dry run with a test trainee

Do this first with only yourself as a trainee, using a **second e-mail address**, so you walk the lab as a guest
exactly like the trainees will.

```bash
cd instructor
cp terraform.tfvars.example terraform.tfvars   # fill in subscription_id and your test address
terraform init
terraform apply
terraform output trainee_tfvars
terraform output tenant_id
```

Check:

- [ ] The model deployment was created. If it fails on quota: check **Foundry portal → Quota** for
      `gpt-5.4-mini` in Sweden Central, request more, or set `model_name` / `model_version` to a model that has quota.
- [ ] Accept the invite as the test user (in a private browser window).
- [ ] Follow the main [README](../README.md) as the test user, start to finish, including `terraform destroy`.
- [ ] Note how long each step takes.

## 3. Real setup (a few days before the workshop)

Add every trainee to `trainees` in `terraform.tfvars` and run `terraform apply` again.

Send each trainee (by e-mail or chat, **not** in this public repo):

- the tenant ID (`terraform output tenant_id`)
- the shared values (`terraform output trainee_tfvars`)
- their own short name

Invite links, in case the e-mail didn't arrive: `terraform output invite_links`.

**If a guest invite doesn't work** (the address bounces, or `apply` fails with *"Invitations are blocked for this
directory due to suspicious activity"*), give that trainee a local account in your tenant instead: move them from
`trainees` to `local_trainees` in `terraform.tfvars` (short name => display name and e-mail, which is stored as
contact info only) and run `terraform apply`. They keep
the same resource group name and roles. No e-mail is sent, so send them their login yourself:

```bash
terraform output -json local_trainee_logins
```

They sign in at portal.azure.com with that username (`name@<your tenant>.onmicrosoft.com`), must pick a new password
right away, and will probably be asked to set up Microsoft Authenticator. For `az login` they use the same
`--tenant`. An invite block applies to the whole tenant: open a support request in Entra ID to get it lifted.

## Running the lab (about 25 minutes for the main steps, measured in the dry run)

- **Seating:** pair the trainee who has never used Azure with someone who has built a prototype before.
- **Everyone starts with a fresh `az login`:** a login unused for a day expires (error AADSTS700082).
- **Foundry portal demo (10 min, you, while the first `terraform apply` runs):** open
  [ai.azure.com](https://ai.azure.com) on the shared Foundry resource and show the model deployment, the quota
  (tokens per minute), and the playground. Explain: the resource holds billing, network and the deployment;
  projects are workspaces inside it. Trainees can look along with their Reader role.
- **Exercises A–C** (README step 9) are for everyone, **D** (change the app, ship v2) is optional; **levels 1–3** are for whoever finishes early.
  Level 3 needs the Storage Blob Data Contributor right, which this setup already gives them.
- **Reference pipeline:** `examples/pipeline-github-actions.yml` shows what a pipeline would automate.
  It is not run during the workshop.

## Lessons from the dry run (3–7 Dec)

| What happened | What to do |
| --- | --- |
| Free trial: model deployments and App Service fail with a quota of 0 | Upgrade to pay-as-you-go first (remaining credit stays until day 30), set a budget alert |
| After the upgrade, App Service still had a limit of 0 for days; a quota request was rejected | Only a support request (*Service and subscription limits*) fixed it. Container Apps worked straight away, so the lab uses that |
| West Europe / Sweden Central had no App Service capacity | Use North Europe for the apps; the model stays in Sweden Central |
| `az login --use-device-code` fails with error 530035 | Security defaults block device code: use plain `az login --tenant <id>` |
| A sign-in unused for a day expires (AADSTS700082) | Everyone runs `az login` again at the start of the lab |
| New guests must set up MFA on first sign-in | Part of the pre-work, so it doesn't eat lab time |
| Copying generated commands broke twice (quotes, missing newline) | The README commands now read their values from `terraform output` |
| A new revision or role assignment takes a minute or a few | Tell trainees to wait before they debug |

**Region check on 17 Dec** (as yourself), so you can send trainees an `app_location` that works:

```bash
az group create -n rg-region-test -l northeurope
az containerapp env create -n env-test -g rg-region-test -l northeurope --logs-destination none
az group delete -n rg-region-test --yes --no-wait
```

If the environment can't be created, try `norwayeast` and send that as `app_location`.

## 4. After the workshop and homework

Your free credit runs out 30 days after sign-up; anything still running after that is charged to your card.

```bash
cd instructor
terraform destroy
```

This deletes the trainee resource groups (including anything left in them), the Foundry resource and the guest
users. Then check **Entra ID → Users** and **Resource groups** in the portal to be sure.

## What the trainees can and can't do

| Where | Role | Why |
| --- | --- | --- |
| Their own `rg-workshop-<name>` | Contributor | Build anything, only here |
| Their own `rg-workshop-<name>` | Role Based Access Control Administrator, with a condition | Give their app AcrPull (registry) and Storage Blob Data Contributor (level 3), and no other role |
| `rg-workshop-shared` | Reader | See the Foundry resource in the portal |
| Foundry resource | Cognitive Services OpenAI User | Call the model from their laptop |
| Foundry resource | Role Based Access Control Administrator, with a condition | Give their app access to the model, and no other role |
