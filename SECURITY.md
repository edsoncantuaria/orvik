# Security

Report vulnerabilities privately to the repository owner instead of
opening a public issue. Never commit secrets: configuration is by
environment (see `.env.example`), session and reset tokens are stored
hashed, and payment webhooks are signature-verified before money moves.
