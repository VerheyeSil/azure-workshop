# Part 3 demo: portal vs code (about 15 minutes)

Run as yourself (instructor). Do `terraform init` in this folder beforehand, and put your
`subscription_id = "..."` in a `terraform.tfvars` here.

1. **Portal (5 min).** Create resource group `rg-demo-portal`, then a storage account in it.
   Click through every tab (Basics, Advanced, Networking, Data protection, Encryption, Tags) and say out
   loud how many choices there are. *"Will you remember all of these next month?"*
2. **Code (5 min).** Show `main.tf`: the same two things in about 20 lines. `terraform plan`, read the `+`
   lines out loud, `terraform apply`. Show both resource groups side by side in the portal.
3. **Change (3 min).** Uncomment the `tags` block, `terraform plan`: one `~`, nothing else.
   Bonus: change something by hand in the portal on `rg-demo-code`, run `terraform plan` again, and show
   that Terraform notices the drift.
4. **Clean up (2 min).** Portal: delete `rg-demo-portal` (you have to type its name).
   Code: `terraform destroy`. *"Which one would you rather do for 20 resources?"*
