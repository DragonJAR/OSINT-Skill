# Read-Only Secret Validators

## CRITICAL RULES
- Use ONLY read-only endpoints (no create/modify/delete/send)
- Tag every validation with detectability level
- Record: checked_at (UTC), truncated response, scope/account-ID
- If RoE forbid validation, mark `validation_skipped_by_policy`

## Provider Validators

### Postman PMAK
```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "X-Api-Key: YOUR_PMAK" \
  https://api.getpostman.com/me
```
- 200 = valid, 401 = invalid
- Detectability: MEDIUM
- Returns: user name, email, plan type

### AWS Access Key
```python
import boto3, json
sts = boto3.client('sts',
    aws_access_key_id='AKIA...',
    aws_secret_access_key='...')
result = sts.get_caller_identity()
print(json.dumps(result, default=str))
```
- Logs to CloudTrail
- Detectability: MEDIUM
- Returns: Account ID, User ARN, User ID

### GitHub PAT
```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "Authorization: token ghp_..." \
  https://api.github.com/user
```
- 200 = valid, 401 = invalid
- Detectability: LOW
- Returns: username, scopes (X-OAuth-Scopes header)

### Slack Token
```bash
curl -s -X POST \
  -H "Authorization: Bearer xoxb-..." \
  https://slack.com/api/auth.test
```
- 200 + ok:true = valid
- Detectability: LOW
- Returns: team name, user name, bot flag

### Anthropic API Key
```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "x-api-key: sk-ant-..." \
  -H "anthropic-version: 2023-06-01" \
  https://api.anthropic.com/v1/models
```
- 200 = valid, 401 = invalid
- Detectability: LOW
- Returns: model list

### OpenAI API Key
```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "Authorization: Bearer sk-..." \
  https://api.openai.com/v1/models
```
- 200 = valid, 401 = invalid
- Detectability: LOW
- Returns: model list

### OpenAI Project API Key
```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "Authorization: Bearer sk-proj-..." \
  -H "OpenAI-Organization: org-..." \
  https://api.openai.com/v1/models
```
- 200 = valid, 401 = invalid
- Detectability: LOW
- Returns: model list
- Note: Project-scoped keys (`sk-proj-...`) work without the Organization header; legacy multi-org keys (`sk-...`) require `OpenAI-Organization`.

### npm Token
```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "Authorization: Bearer npm_..." \
  https://registry.npmjs.org/-/whoami
```
- 200 = valid, 401 = invalid
- Detectability: LOW
- Returns: username

### Atlassian API Token
```bash
curl -s -o /dev/null -w "%{http_code}" \
  -u "user@example.com:ATATT3xFfGF0..." \
  https://your-domain.atlassian.net/rest/api/3/myself
```
- 200 = valid, 401 = invalid
- Detectability: MEDIUM
- Returns: account ID, display name

### DataDog API Key (+ APP Key via authenticated request)
```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "DD-API-KEY: xxx" \
  https://api.datadoghq.com/api/v1/validate
```
- 200 + `valid:true` = API key valid (`/api/v1/validate` checks ONLY `DD-API-KEY`)
- To verify the APP key too, hit any application-key-scoped endpoint, e.g.:
  `curl -s -H "DD-API-KEY: xxx" -H "DD-APPLICATION-KEY: yyy" https://api.datadoghq.com/api/v1/monitor`
- 403 with app-key error = API key valid but APP key invalid
- Detectability: LOW
- Returns: validation status

### Stripe Key
```bash
curl -s -o /dev/null -w "%{http_code}" \
  https://api.stripe.com/v1/balance \
  -u "sk_live_...:"
```
- 200 = valid, 401 = invalid
- Detectability: MEDIUM
- Returns: balance object

### HuggingFace Token
```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "Authorization: Bearer hf_..." \
  https://huggingface.co/api/whoami
```
- 200 = valid, 401 = invalid
- Detectability: LOW
- Returns: username, full name, avatar URL

### Cloudflare API Token
```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "Authorization: Bearer <CF_TOKEN>" \
  "https://api.cloudflare.com/client/v4/user/tokens/verify"
```
- 200 + {"status":"active"} = valid
- Detectability: LOW
- Returns: token status, expiration

### Vercel Token
```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "Authorization: Bearer vercel_..." \
  https://api.vercel.com/v2/user
```
- 200 = valid, 401 = invalid
- Detectability: LOW
- Returns: user info, scope

### DigitalOcean Token
```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "Authorization: Bearer dop_v1_..." \
  https://api.digitalocean.com/v2/account
```
- 200 = valid, 401 = invalid
- Detectability: LOW
- Returns: account info, droplet limit, email

## Post-Discovery Enumeration Workflows

### AWS IAM Enumeration (after key validation)
1. `get-user` - identify the user
2. `list-attached-user-policies` - check managed policies
3. `list-user-policies` - check inline policies
4. `list-groups-for-user` - check group memberships
5. `simulate-principal-policy` - evaluate effective permissions
6. Service enumeration: S3 (list-buckets), EC2 (describe-instances), Lambda (list-functions), Secrets Manager (list-secrets), RDS (describe-db-instances)
7. `get-account-authorization-details` - full IAM picture
8. CloudTrail check for recent activity
9. MFA enforcement check

### GitHub PAT Enumeration
1. Check scopes via `X-OAuth-Scopes` header
2. List user/orgs/repos accessible
3. Per-org: list members, repos, secrets, actions variables
4. Per-repo: list secrets, environments, workflows

### Slack Token Enumeration
1. `users.identity` - identify the token owner
2. `conversations.list` - list accessible channels
3. `team.info` - workspace information
4. `users.list` - enumerate team members

### JWT Triage
1. Decode header and payload (base64url)
2. Check algorithm (RS256, HS256, none)
3. Algorithm confusion check (RS -> HS)
4. Brute-force secret (hashcat/john) if HS256
5. `none` algorithm bypass check
6. Verify signature if RS256 (check key exposure)

### Leaked CI Token (GITHUB_TOKEN / PAT) — CI Context Only
Actions' built-in `GITHUB_TOKEN` cannot be probed externally (it is injected per-run and
revoked after the job). If a developer PAT (`ghp_...`/`github_pat_...`) leaks into CI logs,
validate it like any other token:
```bash
curl -s -H "Authorization: token ghp_..." \
  -H "Accept: application/vnd.github+json" \
  https://api.github.com/user
# Check X-OAuth-Scopes header for available permissions
```
- CI-scoped tokens have limited permissions (repo scope only by default)
- Detectability: LOW (if in CI context), MEDIUM (if used externally)

### npm Organization Enumeration
`GET https://registry.npmjs.org/-/orgs` returns **405** — the org list API is not public.
Use instead:
```bash
# (a) Org existence + members via the public website
curl -s -o /dev/null -w "%{http_code}" https://www.npmjs.com/org/{orgname}

# (b) Local CLI with a token (reads the user's org memberships)
npm org ls
```
- 200 on (a) = org exists; then enumerate its packages via
  `https://registry.npmjs.org/-/user/{orgname}/package` (needs auth) or the org's public package list

## Validator Output Schema
```json
{
  "validation_id": "uuid",
  "provider": "aws",
  "pattern_matched": "AKIA...",
  "status": "verified_live",
  "detectability": "medium",
  "checked_at": "2025-05-20T14:30:00Z",
  "response_truncated": {"account_id": "123456789012", "arn": "arn:aws:iam::..."},
  "scope": "user/read-only",
  "notes": ""
}
```
