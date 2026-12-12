# Security Policy

## Reporting a vulnerability

Please report security issues **privately** through GitHub's
["Report a vulnerability"](https://github.com/linhacanabica/mcp-server/security/advisories/new)
(Security tab of this repository). Do not open public issues for vulnerabilities.
We will acknowledge reports and coordinate disclosure with you.

## Scope

This repository contains only a public stdio bridge and example client configs for the
public endpoint `https://linhacanabica.com/mcp`. The endpoint is **read-only**, requires **no
authentication**, and exposes only public content from linhacanabica.com. It has no tools for
submitting forms, registering accounts or buying anything. There are no secrets in this repository;
if you find one, please report it as above.

## Fair use / rate limits

The endpoint is a free public service. Please keep request volume reasonable, cache results on
your side, and avoid loops or bulk scraping. Traffic that looks abusive may be rate limited or
blocked without notice.

## Regulatory note

Content is informational and does not replace medical advice. See the disclaimer in the [README](README.md).
