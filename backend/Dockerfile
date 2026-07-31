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
    BOX_SERVER_PROFILE=production \
    BOX_JAVA_ARGS="-Xmx256m -XX:MaxMetaspaceSize=80m -XX:+UseSerialGC"

# Warm up Lucee's CFML compilation cache at build time. A cold JVM boot plus
# first-time compilation of every .cfc/.cfm can take 5+ minutes on a
# resource-constrained host, which is longer than most platforms' port-scan
# timeout during deploy (observed on Render's free tier). Starting the
# server once during the build, waiting for /api/health, then stopping it
# bakes the compiled WEB-INF/lucee-web/cfclasses/*.class files into this
# layer so the runtime container only has to boot the JVM, not compile.
RUN box server start --force port=8080 host=0.0.0.0 \
    && (timeout 180 sh -c 'until curl -sf http://localhost:8080/api/health >/dev/null; do sleep 2; done') \
    && box server stop

EXPOSE 8080

CMD ["box", "server", "start", "--console", "--force", "port=8080", "host=0.0.0.0"]
