locals {
    sg-ec2-ingress-rules = [
        {
            ec2_name =  "is07297-terraform-ec2"
            ingress_rules = [
                {
                    from_port = 8080
                    to_port = 8080
                    ip_protocol = "tcp"
                    cidr_blocks = ["15.15.1.2/32"]
                    description = "sample ingress desc"   
                }
            ]      
        },
        {
            ec2_name =  "is07297-tf-ec2-work2"
            ingress_rules = [
                {
                    from_port = 32001
                    to_port = 32001
                    ip_protocol = "tcp"
                    cidr_blocks = ["1.50.100.2/32"]
                    description = "sample appl ingress desc"   
                }
            ]                      
        }  
    ]
    sg-ec2-ingress-rules-merge = concat(local.sg-ec2-ingress-rules, module.infra-for-application.sg-ec2-ingress-rules-for-appl)
    sg-ec2-egress-rules = [
        {
            ec2_name =  "is07297-terraform-ec2"
            egress_rules = [
                {
                    from_port = 443
                    to_port = 443
                    ip_protocol = "tcp"
                    cidr_blocks = ["100.1.1.2/32"]
                    description = "sample infra out desc"         
                }
            ]
        }
    ]
    sg-ec2-egress-rules-merge = concat(local.sg-ec2-egress-rules, module.infra-for-application.sg-ec2-egress-rules-for-appl)

    # 🧠 [Default Rule] 정의가 없을 때 사용할 기본 규칙
    default_ingress_rules = []
    default_egress_rules =  []

}

module "infra-for-application" {
  source = "../../infra-for-application"
}

resource "aws_security_group" "sg-ec2" {
    for_each = local.ec2_map

    name = "sgrp-${each.key}"
    description = "Security Group for ${each.key}"

    tags = {
        Name = "sgrp-${each.key}"
    }
}

resource "aws_vpc_security_group_ingress_rule" "sg-ec2" {
    for_each = local.final_ingress_rules_map

    security_group_id = aws_security_group.sg-ec2[each.value.ec2_name].id
    description       = each.value.description
    from_port         = each.value.from_port
    to_port           = each.value.to_port
    ip_protocol       = each.value.ip_protocol
    cidr_ipv4         = each.value.cidr_blocks[0]
}

resource "aws_vpc_security_group_egress_rule" "sg-ec2" {
    for_each = local.final_egress_rules_map

    security_group_id = aws_security_group.sg-ec2[each.value.ec2_name].id
    description       = each.value.description
    from_port         = each.value.from_port
    to_port           = each.value.to_port
    ip_protocol       = each.value.ip_protocol
    cidr_ipv4         = each.value.cidr_blocks[0]
}
