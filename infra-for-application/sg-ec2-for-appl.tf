locals {

}

# output "sg-ec2-ingress-rules-for-appl" {
#     value = local.sg-ec2-ingress-rules-for-appl
#     description = "aa"
# }
# output "sg-ec2-egress-rules-for-appl" {
#     value = local.sg-ec2-egress-rules-for-appl
#     description = "bb"
# }
# 
# 

output "sg-ec2-ingress-rules-for-appl" {
    value = [
        {
            ec2_name =  "is07297-terraform-ec2"
            ingress_rules = [
                {
                    from_port = 30001
                    to_port = 30001
                    ip_protocol = "tcp"
                    cidr_blocks = ["1.1.100.2/32"]
                    description = "sample appl ingress1 desc"   
                },
                {
                    from_port = 8001
                    to_port = 8001
                    ip_protocol = "tcp"
                    cidr_blocks = ["1.2.100.2/32"]
                    description = "sample appl ingress2 desc"   
                },
                {
                    from_port = 443
                    to_port = 443
                    ip_protocol = "tcp"
                    cidr_blocks = ["60.2.100.2/32"]
                    description = "sample appl ingress3 443 desc"   
                }
            ]                      
        },
        {
            ec2_name =  "is07297-tf-ec2-work2"
            ingress_rules = [
                {
                    from_port = 30001
                    to_port = 30001
                    ip_protocol = "tcp"
                    cidr_blocks = ["1.5.100.2/32"]
                    description = "sample appl ingress1 desc"   
                },
                {
                    from_port = 8001
                    to_port = 8001
                    ip_protocol = "tcp"
                    cidr_blocks = ["1.5.100.2/32"]
                    description = "sample appl ingress2 desc"   
                }
            ]                      
        }    
    ]
    description = "Application SG 변경관리를 위한 Ingress Rules"
}

output "sg-ec2-egress-rules-for-appl" {
    value = [
        {
            ec2_name =  "is07297-terraform-ec2"
            egress_rules = [
                {
                    from_port = 30001
                    to_port = 30001
                    ip_protocol = "tcp"
                    cidr_blocks = ["2.1.100.2/32"]
                    description = "sample appl egress1 desc"   
                },
                {
                    from_port = 8001
                    to_port = 8001
                    ip_protocol = "tcp"
                    cidr_blocks = ["2.2.100.2/32"]
                    description = "sample appl egress2 desc"   
                }
            ]                     
        }
    ]
    description = "Application SG 변경관리를 위한 egress Rules"
}