# The test server on AWS

One small EC2 server runs everything with Docker: Caddy (https), the sign-in service and our server with the
browser version. The database is Amazon RDS for PostgreSQL, which only that server can reach. Sign-in codes go
out through Amazon SES. The address is `https://<fixed IP with dashes>.sslip.io/app/`, so no domain is needed.

This is for trying the app with a few people. Nothing is sold there, because `BILLING` is not set.

## Create it

In the AWS console choose the region US East (N. Virginia), open CloudShell and run:

```sh
curl -fsSLO https://raw.githubusercontent.com/shehzadkeyani/project_fitness_app/main/deploy/aws/stack.yml
aws cloudformation deploy --stack-name fit-persona --template-file stack.yml \
  --capabilities CAPABILITY_IAM --parameter-overrides OwnerEmail=<your address>
aws cloudformation describe-stacks --stack-name fit-persona --query 'Stacks[0].Outputs'
```

Open the link that AWS emails to that address, or no codes are sent. The first start builds the app on the
server. `/var/log/cloud-init-output.log` there shows how far it is.

New SES accounts are in a sandbox: codes reach only addresses verified under SES, Identities.

## Look after it

Connect with EC2, Connect, Session Manager. There is no SSH port. Then:

```sh
sudo -i
cd /opt/fit-persona/source/deploy/aws
git pull && ./deploy.sh                                              # update to the latest version
alias dc='docker compose --env-file /etc/fit-persona/compose.env'
dc logs --tail 50 api                                                # what the server says
dc run --rm foods                                                    # load the USDA food data
```

Passwords and keys are in `/etc/fit-persona` and AWS Secrets Manager, never in this repository.
Uploaded videos are only on the server's disk, and are lost if the server is replaced.

## Remove it

Turn off deletion protection on the database, then delete the stack in CloudFormation. The database leaves a
last snapshot, which costs a little until it is deleted too.
