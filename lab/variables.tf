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
  description = "Not used for your resources (they follow your resource group), kept so the instructor's snippet pastes cleanly"
  default     = "swedencentral"
}
