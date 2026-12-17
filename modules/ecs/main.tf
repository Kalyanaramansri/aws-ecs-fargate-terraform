
resource "aws_ecs_cluster" "main" {
  name = "sri-ecs-cluster"

  tags = {
    Name = "sri-ecs-cluster"
  }
}

resource "aws_cloudwatch_log_group" "app" {
  name              = "/ecs/sri-flask-app"
  retention_in_days = 7

  tags = {
    Name = "sri-flask-logs"
  }
}

resource "aws_ecs_task_definition" "app" {
  family                   = "sri-flask-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]

  cpu    = 256
  memory = 512

  execution_role_arn = var.execution_role_arn

  container_definitions = jsonencode([
    {
      name      = "flask-app"
      image     = var.container_image
      essential = true

      portMappings = [
        {
          containerPort = 5000
          protocol      = "tcp"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.app.name
          "awslogs-region"        = "ap-south-1"
          "awslogs-stream-prefix" = "flask"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "app" {
  name            = "sri-flask-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.ecs_security_group_id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = "flask-app"
    container_port   = 5000
  }
}
