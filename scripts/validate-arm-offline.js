#!/usr/bin/env node
// Validação OFFLINE dos templates ARM (não substitui `az deployment ... validate` / `what-if`,
// que rodam dentro dos scripts 02 e 04). Uso: node scripts/validate-arm-offline.js
// Checa: JSON válido, $schema/contentVersion, parâmetros referenciados x declarados,
// variáveis referenciadas x declaradas, parâmetros dos arquivos de exemplo x template,
// apiVersions esperadas, regras de nome e limites de budget/Action Group.
'use strict';
const fs = require('fs');
const path = require('path');

const ARM_DIR = path.join(__dirname, '..', 'infra', 'arm');
const EXPECTED_API = {
  'Microsoft.DataFactory/factories': '2018-06-01',
  'Microsoft.DataFactory/factories/pipelines': '2018-06-01',
  'Microsoft.Insights/actionGroups': '2023-01-01',
  'Microsoft.Insights/metricAlerts': '2018-03-01',
  'Microsoft.Consumption/budgets': '2024-08-01',
  'Microsoft.Portal/dashboards': '2022-12-01-preview',
};
const TEMPLATES = {
  'azuredeploy.json': { scope: 'resourceGroup', params: 'azuredeploy.parameters.example.json' },
  'monitoring.json': { scope: 'resourceGroup', params: 'monitoring.parameters.example.json' },
  'dashboard.json': { scope: 'resourceGroup', params: 'dashboard.parameters.example.json' },
  'budget-subscription.json': { scope: 'subscription', params: 'budget-subscription.parameters.example.json' },
};

let errors = 0;
const out = [];
const ok = (m) => out.push(`  OK    ${m}`);
const fail = (m) => { errors++; out.push(`  ERRO  ${m}`); };

function collectStrings(node, acc = []) {
  if (typeof node === 'string') acc.push(node);
  else if (Array.isArray(node)) node.forEach((n) => collectStrings(n, acc));
  else if (node && typeof node === 'object') Object.values(node).forEach((n) => collectStrings(n, acc));
  return acc;
}

for (const [file, cfg] of Object.entries(TEMPLATES)) {
  out.push(`\n# ${file}`);
  let t;
  try {
    t = JSON.parse(fs.readFileSync(path.join(ARM_DIR, file), 'utf8'));
    ok('JSON válido');
  } catch (e) { fail(`JSON inválido: ${e.message}`); continue; }

  const schemaOk = cfg.scope === 'subscription'
    ? /subscriptionDeploymentTemplate\.json#$/.test(t.$schema)
    : /\/deploymentTemplate\.json#$/.test(t.$schema);
  schemaOk ? ok(`$schema de escopo ${cfg.scope}`) : fail(`$schema não bate com o escopo ${cfg.scope}`);
  t.contentVersion ? ok('contentVersion presente') : fail('contentVersion ausente');

  const strings = collectStrings({ resources: t.resources, outputs: t.outputs, variables: t.variables, parameters: t.parameters });
  const exprs = strings.filter((s) => s.startsWith('[') && s.endsWith(']') && !s.startsWith('[['));
  for (const e of exprs) {
    let depth = 0;
    for (const ch of e) { if (ch === '(') depth++; if (ch === ')') depth--; if (depth < 0) break; }
    if (depth !== 0) fail(`parênteses desbalanceados em ${e.slice(0, 60)}...`);
  }
  ok(`${exprs.length} expressões ARM com parênteses balanceados`);

  const declaredP = new Set(Object.keys(t.parameters || {}));
  const declaredV = new Set(Object.keys(t.variables || {}));
  const usedP = new Set(); const usedV = new Set();
  for (const e of exprs) {
    for (const m of e.matchAll(/parameters\('([^']+)'\)/g)) usedP.add(m[1]);
    for (const m of e.matchAll(/variables\('([^']+)'\)/g)) usedV.add(m[1]);
  }
  [...usedP].filter((p) => !declaredP.has(p)).forEach((p) => fail(`parâmetro usado e não declarado: ${p}`));
  [...declaredP].filter((p) => !usedP.has(p)).forEach((p) => fail(`parâmetro declarado e não usado: ${p}`));
  [...usedV].filter((v) => !declaredV.has(v)).forEach((v) => fail(`variável usada e não declarada: ${v}`));
  ok(`parâmetros (${declaredP.size}) e variáveis (${declaredV.size}) consistentes`);

  for (const r of t.resources) {
    const exp = EXPECTED_API[r.type];
    if (!exp) fail(`tipo fora da lista permitida: ${r.type}`);
    else if (r.apiVersion !== exp) fail(`${r.type} com apiVersion ${r.apiVersion}, esperado ${exp}`);
    else ok(`${r.type}@${r.apiVersion}`);

    if (r.type === 'Microsoft.Consumption/budgets') {
      const n = Object.keys(r.properties.notifications || {});
      n.length <= 5 ? ok(`budget com ${n.length} notificações (máx. 5)`) : fail('budget com mais de 5 notificações');
      const th = n.map((k) => `${r.properties.notifications[k].thresholdType}:${r.properties.notifications[k].threshold}`).sort();
      const want = ['Actual:100', 'Actual:50', 'Actual:80', 'Forecasted:100'];
      JSON.stringify(th) === JSON.stringify(want) ? ok('limites 50/80/100 real + 100 previsto') : fail(`limites inesperados: ${th}`);
      r.properties.timeGrain === 'Monthly' ? ok('timeGrain Monthly') : fail('timeGrain diferente de Monthly');
    }
    if (r.type === 'Microsoft.Insights/metricAlerts') {
      const c = r.properties.criteria.allOf[0];
      (c.metricName === 'PipelineFailedRuns' && c.operator === 'GreaterThan' && c.threshold === 0)
        ? ok('alerta: PipelineFailedRuns > 0') : fail('critério do alerta inesperado');
    }
    if (r.type === 'Microsoft.Portal/dashboards') {
      const parts = r.properties.lenses[0].parts;
      ok(`dashboard com ${parts.length} tiles`);
    }
    if (r.type === 'Microsoft.DataFactory/factories') {
      r.identity && r.identity.type === 'SystemAssigned' ? ok('ADF com identidade gerenciada') : fail('ADF sem identidade gerenciada');
      r.tags ? ok('ADF com tags') : fail('ADF sem tags');
    }
    if (r.type === 'Microsoft.DataFactory/factories/pipelines') {
      const types = r.properties.activities.map((a) => a.type).join('+');
      types === 'Wait+SetVariable' ? ok('pipeline: Wait + SetVariable') : fail(`atividades inesperadas: ${types}`);
    }
  }

  // Arquivo de parâmetros de exemplo
  const pf = path.join(ARM_DIR, cfg.params);
  try {
    const p = JSON.parse(fs.readFileSync(pf, 'utf8')).parameters;
    const extra = Object.keys(p).filter((k) => !declaredP.has(k));
    extra.length ? fail(`${cfg.params} tem parâmetros que o template não conhece: ${extra}`) : ok(`${cfg.params} compatível`);
    const required = [...declaredP].filter((k) => !('defaultValue' in t.parameters[k]));
    const missing = required.filter((k) => !(k in p));
    missing.length ? fail(`${cfg.params} sem parâmetros obrigatórios: ${missing}`) : ok(`obrigatórios cobertos: ${required.join(', ') || '(nenhum)'}`);
    if (p.tags) {
      const want = ['projeto', 'ambiente', 'dono', 'centro-de-custo', 'desafio', 'criado-via', 'expira-em'];
      const miss = want.filter((k) => !(k in p.tags.value));
      miss.length ? fail(`tags faltando: ${miss}`) : ok('7 tags obrigatórias presentes');
    }
  } catch (e) { fail(`${cfg.params}: ${e.message}`); }
}

// Regras de nome (docs/nomenclatura.md)
out.push('\n# nomes');
const names = {
  adf: ['adf-dio-dbx-dev-brs-001', /^[A-Za-z0-9]+(?:-[A-Za-z0-9]+)*$/, 63],
  dashboard: ['dash-dio-dbx-dev-brs-001', /^[a-zA-Z0-9-]{3,24}$/, 24],
  agShort: ['ag-diodbx', /^.{1,12}$/, 12],
  storageReservado: ['stdiodbxdevbrs002', /^[a-z0-9]{3,24}$/, 24],
  keyVaultReservado: ['kv-dio-dbx-dev-brs-002', /^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$/, 24],
};
for (const [k, [n, re, max]] of Object.entries(names)) {
  re.test(n) && n.length <= max ? ok(`${k}: ${n} (${n.length}/${max})`) : fail(`${k}: ${n} fora da regra`);
}

out.push(`\nResultado: ${errors === 0 ? 'APROVADO' : `${errors} erro(s)`}`);
console.log(out.join('\n'));
process.exit(errors ? 1 : 0);
