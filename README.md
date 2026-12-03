# Azure workshop: your own AI web app on Azure

In this lab you build a small Python web app that answers questions with an AI model, and run it on Azure.
You create everything with Terraform, and there is **no API key or password anywhere in your code**:
your app signs in with its own identity.

```
Your laptop ──az login──▶ Azure (workshop tenant)
                             │
   rg-workshop-<you>         │          rg-workshop-shared
   ┌──────────────────────┐  │          ┌───────────────────────┐
   │ App Service plan (B1)│  │          │ Foundry resource      │
   │ Web app ─ managed ───┼──┼─ role ──▶│  └─ model deployment  │
   │           identity   │  │          └───────────────────────┘
   └──────────────────────┘
```

## Before the workshop

1. Accept the guest invitation in your e-mail and set up two-step verification (Microsoft Authenticator app) when asked.
2. Install: [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli), [Terraform](https://developer.hashicorp.com/terraform/install), [uv](https://docs.astral.sh/uv/getting-started/installation/) (it installs Python for you), [Git](https://git-scm.com/downloads) and [VS Code](https://code.visualstudio.com/).
3. Check that everything works, including signing in:

   ```bash
   az version
   terraform -version
   uv --version
   git --version
   az login --tenant <tenant id from your instructor>
   ```

   Don't use `--use-device-code`: the workshop tenant blocks that sign-in method.

## The lab

### 1. Sign in to the workshop tenant

```bash
az login --tenant <tenant id from your instructor>
az account show --output table
```

You should see **Azure subscription 1**. If not: `az account set --subscription <subscription id>`.

### 2. Get the code

```bash
git clone https://github.com/VerheyeSil/azure-workshop.git
cd azure-workshop/lab
```

### 3. Fill in your settings

Copy `terraform.tfvars.example` to `terraform.tfvars` and fill it in.
Your `name` must be exactly the name your instructor registered (your resource group is `rg-workshop-<name>`).
The other values come from your instructor.

### 4. Run the app on your laptop first

Copy `.env.example` to `.env` and fill it in, then:

```bash
uv run --python 3.12 --with-requirements app/requirements.txt app/app.py
```

The first time, uv downloads Python and the packages; after that it starts in a second.

Open http://localhost:8000 and ask a question. It works without a key because `DefaultAzureCredential`
uses your `az login`, and you have the role *Cognitive Services OpenAI User* on the model.

### 5. Create your Azure resources

```bash
terraform init
terraform plan
terraform apply
```

Read the plan before you type `yes`: it should create **4** resources (a random number, an App Service plan,
a web app and a role assignment). At the end Terraform prints your `url` and a `deploy_command`.

### 6. Deploy your code

```bash
cd app
terraform -chdir=.. output -raw deploy_command
```

Copy the command it prints and run it (still in the `app` folder). Azure installs your packages and starts the
app; this takes a few minutes.

### 7. Try it

Open your `url`. Ask a question.
If you get a permission error, wait 5 minutes: new role assignments take a moment to arrive.

### 8. Look around in the portal

At [portal.azure.com](https://portal.azure.com), make sure the workshop directory is selected (top right), then:

- **Resource groups → rg-workshop-\<you\>**: what Terraform made.
- **Access control (IAM)**: why you can build here, and not in your neighbour's group.
- Web app → **Identity**: the managed identity your app signs in with.
- Web app → **Log stream**: watch requests come in while you use the app.
- **rg-workshop-shared**: the Foundry resource. Can you change it? Why not?

### 9. Clean up

```bash
cd ..
terraform destroy
```

Your resource group stays (it belongs to the instructor), but it should be empty afterwards.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| `AuthorizationFailed` during `terraform apply` | Wrong subscription or name: check `az account show` and `name` in `terraform.tfvars` |
| `No available instances to satisfy this request` | Azure is out of capacity in that region: add `app_location = "northeurope"` (or `germanywestcentral`, `francecentral`) to `terraform.tfvars` and run `terraform apply` again |
| `resource group not found` | Your `name` doesn't match the one the instructor registered |
| App shows *PermissionDenied* or *401* | Wait 5 minutes for the role assignment, then refresh |
| App shows an error page right after deploying | Web app → **Log stream** in the portal shows the real error |
| `uv` not found right after installing | Open a new terminal so it picks up the new PATH |
| Sign-in error 530035 | You used `--use-device-code`: run plain `az login --tenant <tenant id>` |
