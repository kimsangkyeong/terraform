
locals {
    ec2-standard-infos = [
        {
            name = "is07297-terraform-ec2"
            ami = "ami-04fcc2023d6e37430"
            instance_type = "t2.micro" 
        }
    ]

    # 2-1. EC2 List -> Map 변환 (리소스를 만들기 위해)
    ec2_map = { for item in local.ec2-standard-infos : item.name => item }

    #--------------< ingress >------------
    # 2-2. SG Rules List -> Map 변환 (빠른 검색/Lookup을 위해)
    # 결과: { "is07297-terraform-ec2" = [규칙1, 규칙2], ...  : 이것을 하려면, 아래의 value에 ... 을 추가해서 key 중복 오류에는 append 하도록 처리한다.}
    sg_ingress_rules_lookup = { 
        for item in local.sg-ec2-ingress-rules-merge : item.ec2_name => item.ingress_rules... 
    }

    # 2-3. 최종 규칙 리스트 생성 (Flattening + Conditional Logic)
    # 모든 EC2를 순회하면서 -> 규칙이 있으면 가져오고 -> 없으면 Default를 넣어서 -> 평탄화(Flatten)
    final_ingress_rules_list = flatten([
        for ec2 in local.ec2-standard-infos  : [
            # 로직:
            # 1. grouped_rules에 내 이름(ec2.name)이 있는지 확인 (contains keys)
            # 2. 있으면 -> 해당 그룹의 모든 규칙 리스트를 flatten해서 병합
            # 3. 없으면 -> default_rules 사용
            can(local.sg_ingress_rules_lookup[ec2.name]) ?
                flatten([
                    for rules in local.sg_ingress_rules_lookup[ec2.name] : [
                        for rule in rules : merge(rule, { ec2_name = ec2.name })
                    ]
                ])
                : 
                local.default_ingress_rules
        ]
    ])

    # 2-4. 최종 규칙을 Map으로 변환 (for_each 사용을 위해)
    final_ingress_rules_map = { 
        for rule in local.final_ingress_rules_list : 
            "${rule.ec2_name}-${rule.ip_protocol}-${rule.from_port}-${rule.description}" => rule
    }    
    #------------< egress >----------------
    # 2-5. SG Rules List -> Map 변환 (빠른 검색/Lookup을 위해)
    # 결과: { "is07297-terraform-ec2" = [규칙1, 규칙2], ...  : 이것을 하려면, 아래의 value에 ... 을 추가해서 key 중복 오류에는 append 하도록 처리한다.}
    sg_egress_rules_lookup = { 
        for item in local.sg-ec2-egress-rules-merge : item.ec2_name => item.egress_rules... 
    }

    # 2-6. 최종 규칙 리스트 생성 (Flattening + Conditional Logic)
    # 모든 EC2를 순회하면서 -> 규칙이 있으면 가져오고 -> 없으면 Default를 넣어서 -> 평탄화(Flatten)
    # 모든 EC2를 순회하면서 -> 규칙이 있으면 가져오고 -> 없으면 Default를 넣어서 -> 평탄화(Flatten)
    final_egress_rules_list = flatten([
        for ec2 in local.ec2-standard-infos  : [
            # 로직:
            # 1. grouped_rules에 내 이름(ec2.name)이 있는지 확인 (contains keys)
            # 2. 있으면 -> 해당 그룹의 모든 규칙 리스트를 flatten해서 병합
            # 3. 없으면 -> default_rules 사용
            can(local.sg_egress_rules_lookup[ec2.name]) ?
                flatten([
                    for rules in local.sg_egress_rules_lookup[ec2.name] : [
                        for rule in rules : merge(rule, { ec2_name = ec2.name })
                    ]
                ])
                : 
                local.default_egress_rules
        ]
    ])

    # 2-7. 최종 규칙을 Map으로 변환 (for_each 사용을 위해)
    final_egress_rules_map = { 
        for rule in local.final_egress_rules_list : 
            "${rule.ec2_name}-${rule.ip_protocol}-${rule.from_port}-${rule.description}" => rule
    }    
}

resource "aws_instance" "ec2-instance" {
    for_each = local.ec2_map

    ami = each.value.ami
    instance_type = each.value.instance_type
    vpc_security_group_ids = [aws_security_group.sg-ec2[each.key].id]
}

