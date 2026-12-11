# 5. S3 Trigger → Lambda

Події створення об’єктів під `uploads/` передаються Lambda. Функція пише назву події, бакет, ключ і розмір у CloudWatch Logs.

Перед запуском потрібні AWS CLI v2, Terraform та авторизований AWS-профіль. Виберіть профіль через `AWS_PROFILE`. Регіон за замовчуванням — `us-east-1`.

```sh
terraform init
terraform apply
```

```sh
region=$(terraform output -raw region)
aws s3 cp sample.txt "s3://$(terraform output -raw bucket)/uploads/sample.txt" --region "$region"
aws logs tail "$(terraform output -raw log_group)" --region "$region" --since 10m --follow
```

Дочекайтеся повідомлення з `uploads/sample.txt`. Зробіть знімок рядка в CloudWatch Logs або терміналі.

## Видалення ресурсів

Після демонстрації виконайте `terraform destroy` у цьому каталозі. Виконуйте команду лише для стану цього навчального проєкту.
 Під час видалення цього навчального бакета об’єкти також видаляються.

## Підтвердження роботи

- [Справжня подія S3 у CloudWatch Logs](evidence/cloudwatch.png)
