variable "subscription_id" {
  type        = string
  description = "Your subscription ID (az account show --query id -o tsv)"
}

variable "location" {
  type        = string
  description = "Azure region for everything"
  default     = "swedencentral"
}

variable "trainees" {
  type        = map(string)
  description = "Trainee short name => e-mail address. Names: lowercase letters and digits only."

  validation {
    condition     = alltrue([for k in keys(var.trainees) : can(regex("^[a-z][a-z0-9]{1,14}$", k))])
    error_message = "Trainee names must be 2-15 characters: lowercase letters and digits, starting with a letter."
  }
}

variable "local_trainees" {
  type = map(object({
    display_name = string
    email        = optional(string)
  }))
  description = "Fallback for trainees whose guest invite doesn't work. Short name => display name and (optional) e-mail. They get a local account (name@<your tenant>.onmicrosoft.com) instead of an invite; the e-mail is only stored as contact info, not used to sign in."
  default     = {}

  validation {
    condition     = alltrue([for k in keys(var.local_trainees) : can(regex("^[a-z][a-z0-9]{1,14}$", k))])
    error_message = "Trainee names must be 2-15 characters: lowercase letters and digits, starting with a letter."
  }
}

variable "model_name" {
  type        = string
  description = "Model to deploy. Check the Foundry model catalog if this one isn't available."
  default     = "gpt-5.4-mini"
}

variable "model_version" {
  type    = string
  default = "2026-03-17"
}

variable "model_capacity" {
  type        = number
  description = "Thousands of tokens per minute for the whole group. Keep it low to control cost."
  default     = 50
}
