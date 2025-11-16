resource "aws_s3_bucket" "raw_data" {
  bucket = "${var.project_name}-raw-data"
  acl    = "private"
}

resource "aws_s3_bucket" "processed_data" {
  bucket = "${var.project_name}-processed-data"
  acl    = "private"
}

resource "aws_db_instance" "finance_db" {
  identifier         = "${var.project_name}-db"
  engine             = "mysql"
  instance_class     = "db.t3.micro"
  allocated_storage  = 20
  username           = "admin"
  password           = "ChangeMe123!"
  skip_final_snapshot = true
}

resource "aws_ecs_cluster" "etl_cluster" {
  name = "${var.project_name}-etl-cluster"
}

resource "aws_ecs_task_definition" "etl_task" {
  family                   = "${var.project_name}-etl-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"

  container_definitions = jsonencode([{
    name      = "etl-container"
    image     = "public.ecr.aws/my-etl-image:latest"
    essential = true
    environment = [
      { name = "S3_RAW_BUCKET", value = aws_s3_bucket.raw_data.bucket },
      { name = "S3_PROCESSED_BUCKET", value = aws_s3_bucket.processed_data.bucket }
    ]
  }])
}

resource "aws_sns_topic" "alerts" {
  name = "${var.project_name}-alerts"
}

resource "aws_cloudwatch_metric_alarm" "etl_failure_alarm" {
  alarm_name          = "${var.project_name}-etl-failure"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "FailedTasks"
  namespace           = "AWS/ECS"
  period              = "300"
  statistic           = "Sum"
  threshold           = 0
  alarm_actions       = [aws_sns_topic.alerts.arn]
}