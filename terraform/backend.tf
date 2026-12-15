terraform {
  backend "s3" {
    bucket       = "ibrahim-bankapp-remote-state-file"
    key          = "bankapp/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}