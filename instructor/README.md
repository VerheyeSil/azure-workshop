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
| Their own `rg-workshop-<name>` | Role Based Access Control Administrator, with a condition | Give their app read access to their own registry (AcrPull), and no other role |
| `rg-workshop-shared` | Reader | See the Foundry resource in the portal |
| Foundry resource | Cognitive Services OpenAI User | Call the model from their laptop |
| Foundry resource | Role Based Access Control Administrator, with a condition | Give their app access to the model, and no other role |
