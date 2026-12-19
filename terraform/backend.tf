terraform {
  backend "s3" {
    bucket  = "techfest-tfstate-412353229243-ap-south-1"
    key     = "techfest/terraform.tfstate"
    region  = "ap-south-1"
    encrypt = true
  }
}
