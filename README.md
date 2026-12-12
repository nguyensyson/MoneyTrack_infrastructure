# MoneyTrack Infrastructure

Terraform cho hạ tầng AWS của MoneyTrack.

- Backend: ECS Fargate, ALB, RDS MySQL
- Frontend: S3, CloudFront, Route 53 (sơ đồ `FE_diagram.drawio`)

## Cấu trúc

```
.
├── bootstrap/        # Chạy 1 lần: S3 lưu state + DynamoDB khóa state
├── modules/          # Khối hạ tầng tái sử dụng
│   ├── network/      # [BE] VPC, subnet, internet gateway, route table
│   ├── security/     # [BE] Security group: ALB -> ECS -> RDS
│   ├── ecr/          # [BE] Docker registry
│   ├── rds/          # [BE] MySQL
│   ├── alb/          # [BE] Load balancer
│   ├── ecs/          # [BE] Cluster, task, service, IAM, log
│   └── static-site/  # [FE] S3, CloudFront, ACM, Route 53
└── envs/
    └── dev/
        ├── backend/  # state riêng, chạy terraform tại đây
        └── frontend/ # state riêng, chạy terraform tại đây
```

Mỗi module có `main.tf`, `variables.tf`, `outputs.tf`. Backend và frontend tách state nên apply/destroy độc lập.

## Triển khai

Yêu cầu: Terraform >= 1.10, AWS CLI đã cấu hình credential.

**1. Bootstrap (chỉ lần đầu)**

```bash
cd bootstrap
terraform init
terraform apply
```

State của bootstrap lưu local (`bootstrap/terraform.tfstate`) và không được commit, hãy giữ file này.

Điền tên bucket (output `state_bucket`) vào `backend.tf` của cả `envs/dev/backend` và `envs/dev/frontend`.

**2. Backend**

```bash
cd envs/dev/backend
cp terraform.tfvars.example terraform.tfvars   # điền mật khẩu và secret
terraform init
terraform apply
```

Sau khi push image lên `ecr_repository_url`, cho ECS lấy bản mới:

```bash
aws ecs update-service --cluster moneytrack-dev-cluster --service moneytrack-dev-service --force-new-deployment
```

**3. Frontend**

```bash
cd envs/dev/frontend
terraform init
terraform apply
```

- Không cần `terraform.tfvars` nếu chưa có domain. Muốn dùng domain riêng thì hosted zone Route 53 phải tồn tại trước.

Deploy code do workflow `.github/workflows/deploy.yml` trong repo `MoneyTrack_FE` thực hiện. Khai báo các biến tại **Settings → Secrets and variables → Actions → Variables**:

| Biến | Giá trị |
|---|---|
| `AWS_ROLE_ARN` | ARN của IAM role tạo thủ công |
| `S3_BUCKET` | output `bucket_name` |
| `CLOUDFRONT_DISTRIBUTION_ID` | output `distribution_id` |
| `NEXT_PUBLIC_API_URL` | URL HTTPS của backend |

OIDC provider và IAM role cho GitHub Actions được tạo thủ công, Terraform không quản lý. Gắn policy sau cho role (thay 2 ARN bằng output `bucket_arn` và `distribution_arn`):

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "<bucket_arn>"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "<bucket_arn>/*"
    },
    {
      "Effect": "Allow",
      "Action": "cloudfront:CreateInvalidation",
      "Resource": "<distribution_arn>"
    }
  ]
}
```

Trust policy của role cần cho phép `sub` = `repo:nguyensyson/MoneyTrack_FE:ref:refs/heads/main` và `aud` = `sts.amazonaws.com`.

## Thêm môi trường

Copy `envs/dev` thành `envs/prod` (bỏ thư mục `.terraform` và `terraform.tfvars`), rồi sửa:

- `backend.tf`: `key = "prod/backend/terraform.tfstate"` và `"prod/frontend/terraform.tfstate"`
- `variables.tf`: `environment = "prod"`
- `backend/main.tf`: với RDS đặt `multi_az = true`, `skip_final_snapshot = false`
