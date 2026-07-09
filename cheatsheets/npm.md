# npm / Node.js

```bash
node -v && npm -v               # versões

npm init -y                     # package.json
npm install pacote              # dependência
npm install -D pacote           # devDependency
npm update                      # atualizar deps
npm audit fix                   # corrigir vulnerabilidades

npm run dev                     # script dev
npm run build                   # build
npm run test                    # testes

npx create-next-app@latest .    # scaffold
npx tsc --noEmit                # typecheck TS

# limpar
rm -rf node_modules package-lock.json
npm install
```
