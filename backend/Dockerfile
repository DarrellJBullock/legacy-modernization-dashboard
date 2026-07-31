# ---------------------------------------------------------------------------
# AcmeOps Legacy Modernization Dashboard - CFML API container
#
# Uses CommandBox + Lucee (open-source CFML engine) instead of Adobe
# ColdFusion so the whole stack can run anywhere with just Docker, no
# licensing step required for a portfolio demo.
#
# To swap in real Adobe ColdFusion for a production-style deployment, see the
# "Swapping in Adobe ColdFusion" section of the root README.md - the CFML
# source under api/, services/, models/, and legacy/ is written to be
# engine-portable (no Lucee-only syntax).
# ---------------------------------------------------------------------------
FROM ortussolutions/commandbox:lucee5

WORKDIR /app

COPY box.json ./
COPY server.json ./
COPY . .

ENV CFML_PORT=8080 \
    PORT=8080 \
    BOX_SERVER_PROFILE=production

EXPOSE 8080

CMD ["box", "server", "start", "--console", "--force", "port=8080", "host=0.0.0.0"]
