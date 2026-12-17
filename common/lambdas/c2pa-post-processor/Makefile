define CONFIG_JSON
{
	"module": "@nulib/iiif-c2pa-signer",
	"config": {
		"secret": "$(C2PA_SECRET)",
		"c2paNodePath": "/opt/index.node"
	}
}
endef
export CONFIG_JSON

config:
	mkdir -p $(OUTPUT_DIR)/serverless-iiif/hooks
	printf '%s\n' "$$CONFIG_JSON" > $(OUTPUT_DIR)/serverless-iiif/hooks/01-c2pa.json

build: config
	bun install --no-cache --frozen-lockfile
	mkdir -p $(OUTPUT_DIR)/nodejs/node_modules/@nulib
	C2PA_VERSION=$(bun list | grep @contentauth/c2pa-node | cut -d '@' -f 3) ; \
	bun install --no-save --cwd $(OUTPUT_DIR)/nodejs --omit=dev @contentauth/c2pa-node@${C2PA_VERSION}
	mv $(OUTPUT_DIR)/nodejs/node_modules/@contentauth/c2pa-node/dist/index.node $(OUTPUT_DIR)/index.node
	cp -r ./node_modules/@nulib/iiif-c2pa-signer $(OUTPUT_DIR)/nodejs/node_modules/@nulib/iiif-c2pa-signer