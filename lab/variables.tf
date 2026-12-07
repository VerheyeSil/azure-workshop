variable "name" {
  type        = string
  description = "Your short name, exactly as the instructor registered it (e.g. anna)"
}

variable "subscription_id" {
  type        = string
  description = "Given by the instructor"
}

variable "foundry_id" {
  type        = string
  description = "Resource ID of the shared Foundry resource, given by the instructor"
}

variable "openai_endpoint" {
  type        = string
  description = "Model endpoint, given by the instructor"
}

variable "model_deployment" {
  type        = string
  description = "Name of the model deployment, given by the instructor"
}

variable "location" {
  type        = string
  description = "Region of the shared resources; kept so the instructor's snippet pastes cleanly"
  default     = "swedencentral"
}

variable "app_location" {
  type        = string
  description = "Region for your registry and container app"
  default     = "northeurope"
}

variable "system_prompt" {
  type        = string
  description = "How the model should behave. Change it, run terraform plan, and see what changes."
  default     = "You are a helpful assistant. Answer in at most three sentences."
}
