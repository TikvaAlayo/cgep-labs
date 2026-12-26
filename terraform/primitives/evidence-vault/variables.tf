
variable "project_name" {
  type    = string
  default = "cgep-lab"
}

variable "lock_mode" {
  type        = string
  description = "Object Lock retention mode"
  default     = "GOVERNANCE"

  validation {
    condition     = contains(["GOVERNANCE", "COMPLIANCE"], var.lock_mode)
    error_message = "Select GOVERNANCE or COMPLIANCE."
  }
}

variable "retention_days" {
  type        = number
  description = "Number of days to protect evidence"
  default     = 1
}
