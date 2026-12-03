# Read-Only Secret Validators

## Authorization and Secret-Handling Gate

- Require **specific authorization to validate this credential** under `SKILL.md` §1: name the provider, credential owner or system, exact endpoint, and permitted method. Passive-source access, possession of a leaked secret, or a generic investigation request is not credential-validation authorization.
- Use only the minimum read-only endpoint needed to answer the authorized question. Do not enumerate users, organizations, repositories, permissions, balances, datasets, or other resources unless that exact action is separately in scope. If RoE or the user's scope forbids validation, record `validation_skipped_by_policy` and leave the candidate unverified.
- Never put secrets in command-line arguments, URLs, shell history, transcripts, exception messages, or process listings. Pass them through an environment variable or a permission-restricted file (`0600`), reference the variable in examples, and unset it after use. Do not ask the user to paste credentials into chat.
- Record `checked_at` (UTC), provider, endpoint, authorization reference, HTTP status, detectability, and only the minimum redacted response needed. Mask the secret or store its SHA-256 digest; never emit the raw `pattern_matched` value.
- Treat status codes as evidence about the response, not blanket permission: `200` proves only what that endpoint's documented response body asserts; `401`/`404` can indicate an invalid credential or a different policy; `403`, `429`, and `5xx` are **inconclusive** (permission, quota, WAF, or origin failure). A payload can be rejected because a required header, project, organization, or permission is missing. Retry only within the documented backoff policy and `Retry-After` guidance.

## Safe Invocation Pattern

Supply the value through the environment or an approved secret manager. Pipe a `curl` configuration through stdin so the secret never appears in argv or a temporary file. The values below are variable names, not literal credentials.

```bash
: "${PROVIDER_TOKEN:?set PROVIDER_TOKEN in the environment or an approved secret manager}"
: "${PROVIDER_URL:?set PROVIDER_URL to the authorized read-only endpoint}"
{
  printf 'url = "%s"\n' "$PROVIDER_URL"
  printf 'header = "Authorization: Bearer %s"\n' "$PROVIDER_TOKEN"
} | curl -sS --config - -o /dev/null -w '%{http_code}\n'
unset PROVIDER_TOKEN PROVIDER_URL
```

Use the provider-specific configuration entries below instead of the generic Bearer header where required. A file-based alternative is allowed only with mode `0600`, restricted ownership, no version-control inclusion, and deletion after use. Do not use `curl -H "$SECRET"`, `curl -u "$SECRET"`, or `curl "$URL?token=$SECRET"`: shell expansion places the value in the child process's argv.

## Provider Validators

Apply the status semantics above to every row. Stop at the first authorized identity or validity check; the table does not authorize post-discovery enumeration.

| Provider | Read-only endpoint | Credential configuration entry | Evidence and limits |
|---|---|---|---|
| **Postman PMAK** | `https://api.getpostman.com/me` | `header = "X-Api-Key: ${POSTMAN_API_KEY}"` | `200` plus the expected authenticated-user body = valid here; `401` = rejected here. Do not copy profile fields beyond the authorized minimum. |
| **AWS Access Key** | STS `GetCallerIdentity` | Environment variables `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, optional `AWS_SESSION_TOKEN` | Returns account ID, ARN, and user ID; logs to CloudTrail. Do not call IAM, S3, EC2, Lambda, Secrets Manager, or RDS enumeration APIs. |
| **GitHub PAT** | `https://api.github.com/user` | `header = "Authorization: Bearer ${GITHUB_TOKEN}"` and `header = "Accept: application/vnd.github+json"` | `200` = valid for `/user`; inspect `X-OAuth-Scopes` only when present. A missing scope header does not prove absence of permissions. |
| **Slack Token** | `https://slack.com/api/auth.test` (POST) | `header = "Authorization: Bearer ${SLACK_TOKEN}"` | HTTP `200` plus `ok:true` = valid; HTTP `200` plus `ok:false` = rejected. Do not list users or channels. |
| **Anthropic API Key** | `https://api.anthropic.com/v1/models` | `header = "x-api-key: ${ANTHROPIC_API_KEY}"` and `header = "anthropic-version: 2023-06-01"` | `200` = accepted for model listing, not proof of inference permission or spend limits. |
| **OpenAI API Key** | `https://api.openai.com/v1/models` | `header = "Authorization: Bearer ${OPENAI_API_KEY}"` | `200` = accepted for model listing, not proof that every model or project is accessible. |
| **OpenAI Project API Key** | `https://api.openai.com/v1/models` | `header = "Authorization: Bearer ${OPENAI_PROJECT_KEY}"`; add `header = "OpenAI-Organization: ${OPENAI_ORG_ID}"` and `header = "OpenAI-Project: ${OPENAI_PROJECT_ID}"` only when known and authorized | Do not assume an `sk-proj-` key works without organization/project context, or that legacy keys always require an organization header. Resolve routing from the key's documented context; `403` is inconclusive when context is missing. |
| **npm Token** | `https://registry.npmjs.org/-/whoami` | `header = "Authorization: Bearer ${NPM_TOKEN}"` | `200` = valid for the npm identity endpoint; `401` = rejected here. Do not enumerate organizations or packages. |
| **Atlassian API Token** | `https://your-domain.atlassian.net/rest/api/3/myself` | `user = "${ATLASSIAN_EMAIL}:${ATLASSIAN_API_TOKEN}"` | `200` = valid for `myself`; redact the account identifier. Do not enumerate users, projects, or sites. |
| **DataDog API Key** | `https://api.datadoghq.com/api/v1/validate` | `header = "DD-API-KEY: ${DATADOG_API_KEY}"` | `200` plus `valid:true` = API key valid. This endpoint does not validate an application key; do not query monitors or other resources without separate authorization. |
| **Stripe Key** | `https://api.stripe.com/v1/balance` | `user = "${STRIPE_SECRET_KEY}:"` | `200` = accepted for balance retrieval; record only `livemode`/availability if authorized, not financial values. `402` or `403` can reflect account or permission restrictions and are inconclusive for validity. |
| **HuggingFace Token** | `https://huggingface.co/api/whoami-v2` | `header = "Authorization: Bearer ${HUGGINGFACE_TOKEN}"` | `200` = valid for the current-user endpoint; record only the authorized minimum. Do not enumerate tokens or repositories. |
| **Cloudflare API Token** | `https://api.cloudflare.com/client/v4/user/tokens/verify` | `header = "Authorization: Bearer ${CLOUDFLARE_API_TOKEN}"` | HTTP `200` plus a successful envelope and active state = valid here. An HTTP `200` envelope with `success:false` is not valid. Do not infer zone or account permissions. |
| **Vercel Token** | `https://api.vercel.com/v2/user` | `header = "Authorization: Bearer ${VERCEL_TOKEN}"` | `200` = valid for the current-user endpoint; do not enumerate teams or projects. |
| **DigitalOcean Token** | `https://api.digitalocean.com/v2/account` | `header = "Authorization: Bearer ${DIGITALOCEAN_TOKEN}"` | `200` = valid for account metadata; do not enumerate droplets, keys, or invoices. |

### AWS Example Without Credentials in Source

```python
import os
import boto3

sts = boto3.client(
    'sts',
    aws_access_key_id=os.environ['AWS_ACCESS_KEY_ID'],
    aws_secret_access_key=os.environ['AWS_SECRET_ACCESS_KEY'],
    aws_session_token=os.environ.get('AWS_SESSION_TOKEN'),
)
result = sts.get_caller_identity()
print({'Account': result['Account'], 'Arn': result['Arn'], 'UserId': result['UserId']})
```

Detectability: MEDIUM (AWS), LOW (GitHub, Slack, Anthropic, OpenAI, npm, HuggingFace, Cloudflare, Vercel, DigitalOcean), and provider-dependent for the remaining rows. Record the actual provider behavior rather than inferring detectability from a successful status code.

### GitHub Actions Tokens

The built-in `GITHUB_TOKEN` is injected per run and expires with the job; it is not an externally reusable credential. Do not attempt to validate it outside that run. A leaked developer PAT (`ghp_...`, `github_pat_...`, or another cataloged GitHub token type) can be checked only at the authorized `/user` endpoint and only under the credential-specific gate. CI scope is determined by the workflow and repository settings, not by the token prefix.

## JWT Triage (Offline First)

1. Decode the header and payload locally with base64url; label both as untrusted claims.
2. Record `alg`, `kid`, issuer, audience, and expiry without assuming any claim is verified.
3. Verify the signature offline against an authorized public key or secret; a decoded token is not a valid token.
4. Treat `alg:none`, algorithm-confusion attempts, and key-confusion indicators as findings to assess, not instructions to send bypass requests.
5. Do not brute-force HMAC secrets by default. Secret cracking is a separate, explicitly authorized offline activity; if approved, use a restricted local workspace and never upload candidate secrets or token material to a third party.
6. Online replay or introspection is out of scope unless the exact authorization server and method are separately approved.

## Chinese-Platform Username Endpoints (Unverified Candidates)

These routes appeared in earlier guidance but are **not live-verified in this audit**. Platform APIs, headers, response schemas, and access controls change frequently, especially for logged-in Chinese-platform sessions. Before use, verify the route against a current official or directly observed response and record the observation date; otherwise report it as unavailable or unverified. Never invent an endpoint, header, field, or confidence score to fill a gap.

| Platform | Candidate route | Required verification |
|---|---|---|
| Bilibili | `https://api.bilibili.com/x/web-interface/search/type?search_type=bili_user&keyword=<username>` | Confirm current `Referer` requirements and the actual `data.result[]` schema before relying on it. |
| Zhihu | `https://www.zhihu.com/api/v4/search_v3?t=people&q=<username>` | Confirm whether login, cookies, signed parameters, or a changed schema are required. |
| Weibo | `https://m.weibo.cn/api/container/getIndex?containerid=100103type%3D3%26q%3D<username>&page_type=searchall` | Confirm current container parameters and whether returned cards represent users, posts, or interactions. |

Xiaohongshu, Douyin, and WeChat generally require a logged-in session; do not promise keyless coverage. A returned display name, avatar, or handle is a candidate match only. Do not assign numeric “exact match” thresholds: resolve candidates through independently observed profile evidence and the identity gate in `SKILL.md` §2.1/§2.3.

## Validator Output Schema

```json
{
  "validation_id": "uuid",
  "provider": "postman",
  "endpoint": "https://api.getpostman.com/me",
  "authorization_ref": "scope-record-id",
  "pattern_id": "POSTMAN_API",
  "match_redacted": "PMAK…ef01",
  "match_sha256": "sha256-of-exact-match",
  "status": "verified_live",
  "http_status": 200,
  "detectability": "medium",
  "checked_at": "2026-12-03T00:00:00Z",
  "response_summary": "authenticated user response observed; fields redacted",
  "scope": "credential validation only",
  "notes": ""
}
```

Allowed `status` values: `verified_live`, `rejected`, `inconclusive`, and `validation_skipped_by_policy`. Never include a raw `pattern_matched` field. Redact account IDs, email addresses, balances, ARNs, and response bodies before persisting or sharing the record.

## Archive Snapshot Integrity

Before trusting an archived snapshot as evidence:

1. **Capture-spoofing check:** verify the snapshot's recorded canonical URL matches the claimed one and compare the capture timestamp with the page's own content dates.
2. **Domain-handoff captures:** a domain that changed hands mid-history can have pre-handover snapshots attributed to the post-handover owner. Check RDAP/WHOIS registry history against the capture date; RDAP is primary for gTLDs, while WHOIS availability varies by registry and TLD.
3. **robots.txt laundering:** retroactive robots.txt removal can purge snapshots from public archives while the Wayback retains fragments. Cross-check archive.today and Common Crawl for the same period.
4. **Redundancy rule:** archive to at least two independent services at citation time (Wayback plus archive.today; Perma.cc for citation-grade/legal use). archive.today is not a sole archive of record for a critical finding.
5. Record service, snapshot ID, capture timestamp, and SHA-256 of the rendered page in the evidence log (§44.2).

## Source-Currency Convention

No catalog row in this file or `references/sources.md` carries a `last_verified` semantic-validation stamp. Dated notes elsewhere, such as `references/geoint-forensics.md` §58.3 and `references/recon-pipeline.md` §8.3, are transport observations only. Do not claim that the catalog is fully verified.

For future updates, record `last_verified` only when the exact URL or tool was observed, with a UTC date, response or artifact reference, and the scope of the check. A transport probe establishes reachability only; it does not establish data freshness, authentication requirements, or semantic validity. Failed checks should remain documented as `uncertain (reason)` rather than silently disappearing. Re-sweep quarterly and after vendor incidents or terms-of-service changes. Known historical transitions to track include CrowdTangle (Meta Content Library), IEX Cloud, ProPublica Congress API (api.congress.gov), TrueMedia, and Pushshift (Arctic Shift); verify their current status before reuse.
