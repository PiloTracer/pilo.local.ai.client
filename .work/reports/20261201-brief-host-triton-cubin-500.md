# Brief host incident — Triton cubin missing (HTTP 500)

**Status:** Open · **Updated:** 2026-12-01T23:33:52Z · **Reporter:** pizote.extract
**Needs:** brief-host operator to restore OCR/GPU kernel cache used by `POST /v1/documents`

## Batch result (this call)

| File | Result |
|------|--------|
| `65e90361-d645-4b3c-95bb-07bb376f1cfb.pdf` | **OK** — saved as `65e90361-d645-4b3c-95bb-07bb376f1cfb.txt` |
| `1589b043-87df-4e92-8665-d1a53f8e3f21.pdf` | **HTTP 500** — missing cubin |
| `e4f2e713-8358-4a06-af40-c6637627beef.pdf` | **HTTP 500** — missing cubin |

Client log: `output/dev/failures.log`

## Exact server error (verbatim, both failures)

```text
HTTP 500: {"error": "('Cubin file saved by TritonBundler not found at %s', '/home/admin/.cache/brief/triton/WI5UBNWXDR6FFZ6VXPSEDFY5KBDCB2VRV7BCQFUVENTJBHXAXYBA/triton_poi_fused_4.cubin')"}
```

## Earlier occurrence (same kernel hash, older cache root)

Same `WI5UBNWXDR6FFZ6VXPSEDFY5KBDCB2VRV7BCQFUVENTJBHXAXYBA/triton_poi_fused_4.cubin`, previously under:

```text
/tmp/torchinductor_admin/triton/0/WI5UBNWXDR6FFZ6VXPSEDFY5KBDCB2VRV7BCQFUVENTJBHXAXYBA/triton_poi_fused_4.cubin
```

So the cache root moved (or was reconfigured) from `/tmp/torchinductor_admin/...` to `/home/admin/.cache/brief/triton/...`, but the **same fused kernel id is still missing**.

## Interpretation for brief host

- Not a pizote.extract client bug: HTTPS returned **500** with a JSON body from brief.
- Path is on the brief host as user **`admin`**: `/home/admin/.cache/brief/triton/...`
- Missing file: `triton_poi_fused_4.cubin` under hash dir `WI5UBNWXDR6FFZ6VXPSEDFY5KBDCB2VRV7BCQFUVENTJBHXAXYBA`
- One PDF in the same batch succeeded → API auth, routing, and some document paths work; the failure is tied to the code path that needs that Triton kernel (likely OCR / picture / inductor path). Compare the successful PDF vs the two failures (images vs text-only, page count, etc.).

## Checks on the brief host

```bash
# Health
curl -kfsS https://192.168.100.5:31281/healthz
curl -fsS https://server.aiepic.app/healthz

# Missing object
ls -la /home/admin/.cache/brief/triton/WI5UBNWXDR6FFZ6VXPSEDFY5KBDCB2VRV7BCQFUVENTJBHXAXYBA/ 2>&1
du -sh /home/admin/.cache/brief/triton 2>/dev/null
find /home/admin/.cache/brief -name 'triton_poi_fused_4.cubin' 2>/dev/null
find /tmp -path '*torchinductor*' -name 'triton_poi_fused_4.cubin' 2>/dev/null

# Service logs (adapt unit name)
journalctl -u brief --since '2 hours ago' --no-pager | tail -n 300
```

Reproduce with the two failing PDFs (or any PDF that exercises the same OCR path):

```bash
B64=$(base64 -w 0 /path/to/1589b043-87df-4e92-8665-d1a53f8e3f21.pdf)
curl -kfsS https://192.168.100.5:31281/v1/documents \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -H "User-Agent: brief-client" \
  -d "{\"filename\":\"1589b043-87df-4e92-8665-d1a53f8e3f21.pdf\",\"mode\":\"slow\",\"file\":\"$B64\"}"
```

## Likely remediation (host-side, assumed)

1. Stop the brief / GPU model service.
2. Clear the brief Triton cache (and any leftover inductor cache):

```bash
rm -rf /home/admin/.cache/brief/triton
rm -rf /tmp/torchinductor_admin /tmp/torchinductor_* 2>/dev/null || true
```

3. Start the service; first document that needs that kernel will recompile (may be slow).
4. Re-test the two failing PDFs and confirm `triton_poi_fused_4.cubin` is recreated under `/home/admin/.cache/brief/triton/...`.
5. If the cubin still does not appear: check disk space for `/home/admin`, GPU/CUDA errors, and whether a failed compile is leaving a directory without writing the `.cubin`.

## Client note

pizote.extract will retry those two PDFs after the host is fixed. No client change required for this 500.

## Next action

On brief host: inspect and rebuild `/home/admin/.cache/brief/triton/WI5UBNWXDR6FFZ6VXPSEDFY5KBDCB2VRV7BCQFUVENTJBHXAXYBA/triton_poi_fused_4.cubin`, then retest the two failing PDFs.
