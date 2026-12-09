# 🚀 Prepare for the Azure workshop

**Workshop:** Friday 18 December · **Please finish this by:** Tuesday 15 December · **Time needed:** about 30 minutes

Doing this at home means we spend the workshop building, not installing. Follow the three steps below and tick them off.

## ✉️ Step 1: Accept the invitation

1. Look for an e-mail from **Microsoft** inviting you to **Sandbox Customer Test**. Not there? Check your spam folder.
2. Click **Accept invitation** and sign in with the e-mail address it was sent to.
3. When asked, set up **two-step verification** with the **Microsoft Authenticator** app on your phone. You can't skip this.
4. Check: go to [portal.azure.com](https://portal.azure.com). Top right, under your name, choose **Switch directory** and pick **Sandbox Customer Test**.

## 🛠️ Step 2: Install the tools

You need five tools. Pick your operating system:

**Windows** (in PowerShell):

```powershell
winget install Microsoft.AzureCLI
winget install Hashicorp.Terraform
winget install astral-sh.uv
winget install Git.Git
winget install Microsoft.VisualStudioCode
```

**macOS** (with [Homebrew](https://brew.sh)):

```bash
brew install azure-cli uv git
brew tap hashicorp/tap && brew install hashicorp/tap/terraform
brew install --cask visual-studio-code
```

**Linux or WSL (Ubuntu/Debian, in bash):**

```bash
# Azure CLI
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# Terraform (from HashiCorp's own package repository)
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install -y terraform git

# uv
curl -LsSf https://astral.sh/uv/install.sh | sh

# VS Code (Linux only; on WSL, install VS Code on Windows instead and add the "WSL" extension)
sudo snap install code --classic
```

Other Linux distributions: see the install pages for [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli-linux), [Terraform](https://developer.hashicorp.com/terraform/install) and [uv](https://docs.astral.sh/uv/getting-started/installation/).

> 💡 On WSL, `az login` may not open a browser by itself. If it prints a link, open that link in your Windows browser.

Then, in VS Code, install the **HashiCorp Terraform** extension (Extensions icon on the left, search "HashiCorp Terraform").

> 💡 **Close and reopen your terminal** after installing, so it finds the new tools.

## ✅ Step 3: Check that everything works

Open a **new** terminal and run these one by one. Each should print a version number:

```bash
az version
terraform -version
uv --version
git --version
```

Then sign in to the workshop environment:

```bash
az login --tenant 26ed10e0-0669-4c61-92df-91f619bda24c
az account show --output table
```

A browser window opens: sign in with the account you accepted the invitation with. The last command should show **Azure subscription 1**. 🎉

> ⚠️ Don't use `az login --use-device-code`: that sign-in method is blocked in the workshop environment.

## ☑️ Checklist

- [ ] Invitation accepted and Authenticator set up
- [ ] Five tools installed, plus the Terraform extension in VS Code
- [ ] `az account show` shows **Azure subscription 1**

## 🆘 Something not working?

| Problem | Try this |
| --- | --- |
| No invitation e-mail | Check spam, then message Sil with the address you expected it on |
| `az` / `terraform` / `uv` not found | Close and reopen the terminal; on Windows, restart if needed |
| Sign-in error **530035** | You used `--use-device-code`; run the plain `az login --tenant ...` above |
| "No subscriptions found" | Make sure you signed in with the invited account, then run `az login --tenant ...` again |

Still stuck? **Send Sil a message before the workshop**, so we can fix it in advance.

## 🎒 On the day

- 💻 Your laptop, charged
- 📱 Your phone with the Authenticator app
- 🔑 You'll run `az login` once more at the start: a sign-in unused for a day expires

The lab settings are shared at the start of the workshop. See you on the 18th! 👋
