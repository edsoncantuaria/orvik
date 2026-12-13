.PHONY: check test e2e screenshots build-web build-apk
check:
	npm run check
test:
	npm test
e2e:
	npm run test:e2e
screenshots:
	npm run screenshots
build-web:
	npm run build:web
build-apk:
	npm run build:apk
