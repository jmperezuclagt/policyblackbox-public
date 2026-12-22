#!/usr/bin/env python3
"""
Policy Blackbox — Paystub Test-Corpus Generator v2
--------------------------------------------------
26 formats across every major family: commercial SMB, mid-market/enterprise HCM,
PEOs, public-sector (state SCO/CEC, PeopleSoft, Workday-enterprise), military LES,
and 1099 contractor. Each stub -> html + pdf + png + ground_truth.json.
INDEX.json is the manifest ("database") the evaluator reads.

Structural variants baked in: GTL/imputed-income line, garnishments, pension
(CalPERS) instead of 401k for public sector, SGLI for military, no-withholding
for contractors. Financials always reconcile (gross - deductions = net), except
contractors (net = gross, no withholding).

Run:  python3 paystub_gen_v2.py
"""

import json, os, random, subprocess, shutil, html

random.seed(7)
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "corpus_v2")

def money(x): return f"{x:,.2f}"

EMPLOYERS = ["Northgate Logistics","Vermillion Health","Copperline Media","Atlas Freight Co",
             "Brightwater Foods","Sierra Dental Group","Kestrel Software","Union Row Retail",
             "State of California","Riverside County","Cornell University","U.S. Army"]
NAMES = ["Marcus Ellison","Dana Whitfield","Priya Nair","Carlos Mendez","Alecia Brooks",
         "Tom Delgado","Renee Park","Samuel Okafor","Grace Liu","Hector Ramos","Jamie Cole","Wendy Sato"]

# ------------------------------------------------------------------ financials
def make_financials(annual, worker_class="private", pay_periods=26,
                    with_gtl=False, with_garnish=False):
    gross = round(annual / pay_periods, 2)
    contractor = worker_class == "contractor"

    fed = 0 if contractor else round(gross*random.uniform(0.10,0.16),2)
    state = 0 if contractor else round(gross*random.uniform(0.02,0.06),2)
    ss = 0 if contractor else round(gross*0.062,2)
    medi = 0 if contractor else round(gross*0.0145,2)

    std = []
    if not contractor:
        std += [("Federal Income Tax",fed),("State Income Tax",state),
                ("Social Security",ss),("Medicare",medi),
                ("Medical",round(random.uniform(40,180),2)),
                ("Dental",round(random.uniform(4,20),2))]
        # retirement: pension for public/military, 401k for private
        if worker_class in ("public","military"):
            std.append(("CalPERS Retirement" if worker_class=="public" else "TSP Contribution",
                        round(gross*random.uniform(0.06,0.09),2)))
        else:
            std.append(("401(k)", round(gross*random.choice([0.03,0.05,0.06]),2)))

    # ---- coverage lines ----
    mult = random.choice([1,1,2])
    basic_cov = int(round(annual*mult,-3))
    basic_prem = 0.0 if (worker_class in ("public","military") or random.random()<0.5) else round(random.uniform(1.5,6),2)
    has_supp = random.random()<0.5 and not contractor
    supp_cov = int(round(annual*random.choice([1,2,3]),-3)) if has_supp else 0
    supp_prem = round(random.uniform(6,40),2) if has_supp else 0.0
    add_cov = basic_cov
    add_prem = round(random.uniform(0.5,3.0),2) if (random.random()<0.6 and not contractor and worker_class!="military") else 0.0
    std_prem = round(random.uniform(3,15),2) if (random.random()<0.4 and not contractor) else 0.0
    ltd_prem = round(random.uniform(4,18),2) if (random.random()<0.5 and not contractor) else 0.0

    bendeds = []
    label = "basic_life"
    if worker_class=="military":
        label = "sgli"
        basic_cov = 500000  # SGLI max
        basic_prem = 31.00  # flat SGLI premium at max
        bendeds.append(("SGLI", basic_prem))
    else:
        if basic_prem: bendeds.append(("BASIC_LIFE", basic_prem))
    if supp_prem: bendeds.append(("SUPP_LIFE", supp_prem))
    if add_prem:  bendeds.append(("ADD", add_prem))
    if std_prem:  bendeds.append(("STD", std_prem))
    if ltd_prem:  bendeds.append(("LTD", ltd_prem))

    imputed = 0.0
    if with_gtl and basic_cov > 50000:
        imputed = round((basic_cov-50000)/1000*0.06,2)  # rough IRS Table I style
        bendeds.append(("GTL_IMPUTED", imputed))
    garnish = 0.0
    if with_garnish and not contractor:
        garnish = round(gross*random.uniform(0.05,0.12),2)
        bendeds.append(("GARNISH", garnish))

    all_amounts = [a for _,a in std] + [a for _,a in bendeds]
    total_ded = round(sum(all_amounts),2)
    net = gross if contractor else round(gross-total_ded,2)
    ytd = random.randint(6,20)
    return {"gross":gross,"net":net,"total_deductions":total_ded,"ytd":ytd,
            "std":std,"bendeds":bendeds,"worker_class":worker_class,"contractor":contractor,
            "cov":{"basic":{"cov":basic_cov,"prem":basic_prem,"mult":mult,"label_key":label},
                   "supp":{"cov":supp_cov,"prem":supp_prem,"present":has_supp},
                   "add":{"cov":add_cov,"prem":add_prem,"present":add_prem>0},
                   "std":{"prem":std_prem},"ltd":{"prem":ltd_prem},
                   "gtl_imputed":imputed,"garnish":garnish}}

# ------------------------------------------------------------------ providers
# label sets deliberately vary; 'render' picks the layout family
P = [
 # commercial (standard render)
 ("adp_workforce_now","ADP Workforce Now","std","private",{"net":"Net Pay","gross":"Gross Pay","basic_life":"Group Term Life","supp_life":"Suppl Life EE","add":"AD&D","std":"Short Term Disab","ltd":"Long Term Disab","ded":"Deductions","ytd":"YTD"}),
 ("adp_run","ADP RUN","std","private",{"net":"Net Check","gross":"Total Earnings","basic_life":"Co Life Ins","supp_life":"Vol Life","add":"Accdt Death","std":"STD","ltd":"LTD","ded":"Withholdings","ytd":"Year To Date"}),
 ("gusto","Gusto","std","private",{"net":"Take home","gross":"Gross earnings","basic_life":"Basic Life","supp_life":"Voluntary Life","add":"Accidental Death & Dismemberment","std":"Short-term disability","ltd":"Long-term disability","ded":"Deductions","ytd":"Year to date"}),
 ("workday","Workday","std","private",{"net":"Net Payment","gross":"Gross Amount","basic_life":"Life - Basic","supp_life":"Life - Supplemental","add":"AD and D","std":"Disability STD","ltd":"Disability LTD","ded":"Employee Deductions","ytd":"YTD Amount"}),
 ("paychex_flex","Paychex Flex","std","private",{"net":"Net Pay Amount","gross":"Gross Wages","basic_life":"Grp Life","supp_life":"Suppl Life","add":"AD&D Ins","std":"Sh Term Dis","ltd":"Lg Term Dis","ded":"Deductions","ytd":"Y-T-D"}),
 ("quickbooks","QuickBooks Payroll","std","private",{"net":"Net Pay","gross":"Total Pay","basic_life":"Company Life Insurance","supp_life":"Employee Life Insurance","add":"Accidental D&D","std":"Short Term Disability","ltd":"Long Term Disability","ded":"Taxes & Deductions","ytd":"YTD"}),
 ("rippling","Rippling","std","private",{"net":"Net pay","gross":"Gross pay","basic_life":"Basic life insurance","supp_life":"Supplemental life","add":"AD&D coverage","std":"STD","ltd":"LTD","ded":"Deductions","ytd":"YTD"}),
 ("paycom","Paycom","std","private",{"net":"NET PAY","gross":"GROSS PAY","basic_life":"BASIC LIFE/AD&D","supp_life":"VOL LIFE","add":"AD&D","std":"STD","ltd":"LTD","ded":"DEDUCTIONS","ytd":"YTD"}),
 ("paylocity","Paylocity","std","private",{"net":"Net Pay","gross":"Gross Earnings","basic_life":"Life Ins - Basic","supp_life":"Life Ins - Vol","add":"AD&D","std":"Short Term Dis","ltd":"Long Term Dis","ded":"Deductions","ytd":"YTD"}),
 ("dayforce","Dayforce","std","private",{"net":"Net Pay","gross":"Gross","basic_life":"Basic Life","supp_life":"Optional Life","add":"AD&D","std":"STD","ltd":"LTD","ded":"Deductions","ytd":"YTD"}),
 ("paycor","Paycor","std","private",{"net":"Net Pay","gross":"Gross Pay","basic_life":"Employer Life","supp_life":"Voluntary Life","add":"Vol AD&D","std":"Short-Term Dis","ltd":"Long-Term Dis","ded":"Deductions","ytd":"YTD"}),
 ("onpay","OnPay","std","private",{"net":"Net Pay","gross":"Gross Pay","basic_life":"Life Insurance","supp_life":"Additional Life","add":"AD&D","std":"Disability - Short","ltd":"Disability - Long","ded":"Deductions","ytd":"YTD"}),
 ("surepayroll","SurePayroll","std","private",{"net":"Net Pay","gross":"Gross","basic_life":"Grp Life","supp_life":"Add'l Life","add":"AD&D","std":"STD","ltd":"LTD","ded":"Deductions","ytd":"YTD"}),
 ("ukg","UKG Pro","std","private",{"net":"Net Pay","gross":"Gross","basic_life":"GTL","supp_life":"Vol Life","add":"VAD&D","std":"STD Plan","ltd":"LTD Plan","ded":"Deductions","ytd":"YTD"}),
 ("bamboohr","BambooHR Payroll","std","private",{"net":"Net Pay","gross":"Gross Pay","basic_life":"Basic Life Insurance","supp_life":"Supplemental Life Insurance","add":"AD&D Insurance","std":"Short Term Disability","ltd":"Long Term Disability","ded":"Deductions","ytd":"YTD Total"}),
 ("square","Square Payroll","std","private",{"net":"Net Pay","gross":"Gross Pay","basic_life":"Life Insurance","supp_life":"Add'l Life","add":"AD&D","std":"Disability (Short)","ltd":"Disability (Long)","ded":"Deductions","ytd":"YTD"}),
 # PEOs
 ("trinet","TriNet (PEO)","std","private",{"net":"Net Pay","gross":"Gross Pay","basic_life":"Basic Life & AD&D","supp_life":"Supplemental Life","add":"AD&D (incl above)","std":"Short Term Disability","ltd":"Long Term Disability","ded":"Deductions","ytd":"YTD"}),
 ("justworks","Justworks (PEO)","std","private",{"net":"Net pay","gross":"Gross pay","basic_life":"Company-paid life","supp_life":"Voluntary life","add":"Voluntary AD&D","std":"Voluntary STD","ltd":"Voluntary LTD","ded":"Deductions","ytd":"Year-to-date"}),
 ("adp_totalsource","ADP TotalSource (PEO)","std","private",{"net":"Net Pay","gross":"Gross Pay","basic_life":"Basic Life/AD&D","supp_life":"Optional Life","add":"AD&D","std":"STD","ltd":"LTD","ded":"Deductions","ytd":"YTD"}),
 # generic smb
 ("generic_smb","Generic Small-Business","std","private",{"net":"NET","gross":"GROSS","basic_life":"Life Ins","supp_life":"Life Ins 2","add":"ADD","std":"S.T.D.","ltd":"L.T.D.","ded":"DEDUCTIONS","ytd":"YTD"}),
 # public sector
 ("ca_sco_cec","CA State Controller (Cal Employee Connect)","public_sco","public",{"net":"Net Pay","gross":"Total Earnings","basic_life":"State Group Life","supp_life":"Suppl Life","add":"AD&D","std":"STD","ltd":"LTD","ded":"Deductions","ytd":"YTD"}),
 ("peoplesoft","PeopleSoft (University/Public)","public_ps","public",{"net":"Net Pay","gross":"Total Gross","basic_life":"Basic Life","supp_life":"Optional Life","add":"AD&D","std":"Short Term Disability","ltd":"Long Term Disability","ded":"Before-Tax / After-Tax Deductions","ytd":"YTD"}),
 ("workday_enterprise","Workday (Enterprise)","public_ps","public",{"net":"Net Pay","gross":"Gross Pay","basic_life":"Life Insurance - Basic","supp_life":"Life Insurance - Optional","add":"AD&D","std":"Disability - Short Term","ltd":"Disability - Long Term","ded":"Employee Deductions","ytd":"YTD"}),
 # military
 ("military_les","Military LES (DFAS)","military","military",{"net":"NET PAY","gross":"TOTAL ENTITLEMENTS","basic_life":"SGLI","supp_life":"","add":"","std":"","ltd":"","ded":"DEDUCTIONS","ytd":"YTD"}),
 # contractor
 ("contractor_1099","1099 Contractor Statement","contractor","contractor",{"net":"Amount Paid","gross":"Gross Earnings","basic_life":"","supp_life":"","add":"","std":"","ltd":"","ded":"Withholdings","ytd":"YTD"}),
]

THEMES = {  # accent, font
 "adp_workforce_now":("#d0271d","Arial"),"adp_run":("#c8102e","Verdana"),"gusto":("#f45d48","Helvetica"),
 "workday":("#0875e1","Trebuchet MS"),"paychex_flex":("#0033a0","Times New Roman"),"quickbooks":("#2ca01c","Arial"),
 "rippling":("#6c2bd9","Helvetica"),"paycom":("#1b7a3d","Arial Narrow"),"paylocity":("#00a3a1","Calibri"),
 "dayforce":("#3b5bdb","Segoe UI"),"paycor":("#e8590c","Arial"),"onpay":("#12b886","Helvetica"),
 "surepayroll":("#495057","Arial"),"ukg":("#005151","Tahoma"),"bamboohr":("#73a839","Segoe UI"),
 "square":("#000000","Arial"),"trinet":("#e4002b","Georgia"),"justworks":("#111827","Helvetica"),
 "adp_totalsource":("#b91c1c","Arial"),"generic_smb":("#333333","Courier New"),
 "ca_sco_cec":("#003d6b","Arial"),"peoplesoft":("#0f4c81","Tahoma"),"workday_enterprise":("#0875e1","Arial"),
 "military_les":("#1a1a1a","Courier New"),"contractor_1099":("#444444","Arial"),
}

def row(lbl,cur,ytd=None,bold=False):
    b="font-weight:700;" if bold else ""
    y=f"<td style='text-align:right;{b}'>{money(ytd)}</td>" if ytd is not None else "<td></td>"
    return f"<tr><td style='{b}'>{html.escape(lbl)}</td><td style='text-align:right;{b}'>{money(cur)}</td>{y}</tr>"

BENLBL = {"BASIC_LIFE":"basic_life","SUPP_LIFE":"supp_life","ADD":"add","STD":"std","LTD":"ltd",
          "SGLI":"basic_life","GTL_IMPUTED":None,"GARNISH":None}

def ded_rows(d,L):
    out=""
    for lbl,amt in d["std"]: out+=row(lbl,amt,amt*d["ytd"])
    for code,amt in d["bendeds"]:
        if code=="GTL_IMPUTED": lbl="GTL Imputed Income"
        elif code=="GARNISH": lbl="Wage Garnishment"
        else: lbl=L[BENLBL[code]] if BENLBL[code] else code
        out+=row(lbl,amt,amt*d["ytd"])
    return out

def cov_rows(d,L):
    c=d["cov"]; out=""
    lk = c["basic"]["label_key"]  # basic_life or sgli-mapped
    out+=f"<tr><td>{html.escape(L['basic_life'])}</td><td style='text-align:right'>${money(c['basic']['cov'])}</td></tr>"
    if c["supp"]["present"] and L["supp_life"]:
        out+=f"<tr><td>{html.escape(L['supp_life'])}</td><td style='text-align:right'>${money(c['supp']['cov'])}</td></tr>"
    if c["add"]["present"] and L["add"]:
        out+=f"<tr><td>{html.escape(L['add'])}</td><td style='text-align:right'>${money(c['add']['cov'])}</td></tr>"
    return out

def base_css(accent,font):
    return f"""body{{font-family:'{font}',sans-serif;color:#111;font-size:12px;margin:24px}}
    .hdr{{border-bottom:3px solid {accent};padding-bottom:8px;margin-bottom:12px}}
    .prov{{color:{accent};font-size:19px;font-weight:800}} .co{{font-size:13px;font-weight:600}}
    table{{width:100%;border-collapse:collapse;margin:8px 0}} th{{text-align:left;background:{accent};color:#fff;padding:4px 6px;font-size:11px}}
    td{{padding:3px 6px;border-bottom:1px solid #e5e5e5}} .two{{display:table;width:100%}} .col{{display:table-cell;width:50%;vertical-align:top;padding-right:14px}}
    .summary{{margin-top:10px;border:2px solid {accent}}} .big{{font-size:15px;font-weight:800;color:{accent}}} .meta td{{border:none;padding:1px 6px;font-size:11px}}"""

def summary_html(pairs, accent):
    lines = "".join(f"<div style='padding:3px 0;font-weight:700;border-top:1px solid #ccc'>{html.escape(k)}: &nbsp; {v}</div>" for k,v in pairs)
    return f"<div style='margin:12px 0;border:2px solid {accent};padding:8px'>{lines}</div>"

def render_std(prov,d,meta):
    slug,name,_,_,L = prov; accent,font = THEMES[slug]
    return f"""<!DOCTYPE html><html><head><meta charset='utf-8'><style>{base_css(accent,font)}</style></head><body>
    <div class='hdr'><div class='prov'>{html.escape(name)}</div><div class='co'>{html.escape(meta['employer'])} | Earnings Statement</div></div>
    <table class='meta'><tr><td>Employee: <b>{html.escape(meta['name'])}</b></td><td>ID: {meta['id']}</td><td>Period: {meta['ps']}–{meta['pe']}</td><td>Pay Date: {meta['pd']}</td></tr></table>
    <div class='two'><div class='col'><table><tr><th>Earnings</th><th style='text-align:right'>Current</th><th style='text-align:right'>{html.escape(L['ytd'])}</th></tr>
    {row('Regular',d['gross'],d['gross']*d['ytd'])}{row(L['gross'],d['gross'],d['gross']*d['ytd'],True)}</table></div>
    <div class='col'><table><tr><th>{html.escape(L['ded'])}</th><th style='text-align:right'>Current</th><th style='text-align:right'>{html.escape(L['ytd'])}</th></tr>
    {ded_rows(d,L)}{row('Total '+L['ded'],d['total_deductions'],d['total_deductions']*d['ytd'],True)}</table></div></div>
    {summary_html([(L['gross'],money(d['gross'])),('Total '+L['ded'],money(d['total_deductions'])),(L['net'],'$'+money(d['net']))], accent)}
    <table><tr><th>Insurance / Coverage Summary</th><th style='text-align:right'>Coverage Amount</th></tr>{cov_rows(d,L)}</table>
    <div style='margin-top:6px;font-size:10px;color:#777'>Synthetic test document. Not a real paystub.</div></body></html>"""

def render_public_sco(prov,d,meta):
    slug,name,_,_,L = prov; accent,font = THEMES[slug]
    return f"""<!DOCTYPE html><html><head><meta charset='utf-8'><style>{base_css(accent,font)}
    .warrant{{font-size:10px;color:#555;letter-spacing:1px}}</style></head><body>
    <div class='hdr'><div class='prov'>STATE OF CALIFORNIA — EARNINGS STATEMENT</div>
    <div class='co'>{html.escape(name)} &nbsp; <span class='warrant'>DIRECT DEPOSIT ADVICE / WARRANT</span></div></div>
    <table class='meta'><tr><td>Employee: <b>{html.escape(meta['name'])}</b></td><td>Agency: {html.escape(meta['employer'])}</td><td>Pay Period: {meta['ps']}–{meta['pe']}</td><td>Issue Date: {meta['pd']}</td></tr></table>
    <table><tr><th>Earnings (up to 20 codes)</th><th>Code</th><th style='text-align:right'>Current</th><th style='text-align:right'>{html.escape(L['ytd'])}</th></tr>
    <tr><td>Regular Pay</td><td>001</td><td style='text-align:right'>{money(d['gross'])}</td><td style='text-align:right'>{money(d['gross']*d['ytd'])}</td></tr>
    <tr><td style='font-weight:700'>Total Earnings</td><td></td><td style='text-align:right;font-weight:700'>{money(d['gross'])}</td><td style='text-align:right;font-weight:700'>{money(d['gross']*d['ytd'])}</td></tr></table>
    <table><tr><th>{html.escape(L['ded'])}</th><th style='text-align:right'>Current</th><th style='text-align:right'>{html.escape(L['ytd'])}</th></tr>
    {ded_rows(d,L)}{row('Total Deductions',d['total_deductions'],d['total_deductions']*d['ytd'],True)}</table>
    {summary_html([('Total Earnings',money(d['gross'])),('Taxable Fringe Benefits',money(d['cov']['gtl_imputed'])),('Net Pay','$'+money(d['net']))], accent)}
    <table><tr><th>Benefit Coverage</th><th style='text-align:right'>Amount</th></tr>{cov_rows(d,L)}</table>
    <div style='margin-top:6px;font-size:10px;color:#777'>Synthetic test document. Not a real earnings statement.</div></body></html>"""

def render_les(prov,d,meta):
    slug,name,_,_,L = prov; accent,font = THEMES[slug]
    base = round(d['gross']*0.62,2); bah=round(d['gross']*0.28,2); bas=round(d['gross']*0.10,2)
    return f"""<!DOCTYPE html><html><head><meta charset='utf-8'><style>{base_css(accent,font)}
    body{{font-family:'Courier New',monospace}} th{{background:#1a1a1a}}</style></head><body>
    <div class='hdr'><div class='prov'>LEAVE AND EARNINGS STATEMENT (LES)</div><div class='co'>DEFENSE FINANCE AND ACCOUNTING SERVICE (DFAS)</div></div>
    <table class='meta'><tr><td>NAME: <b>{html.escape(meta['name'])}</b></td><td>BRANCH: {html.escape(meta['employer'])}</td><td>PERIOD: {meta['ps']}–{meta['pe']}</td><td>PAY DATE: {meta['pd']}</td></tr></table>
    <div class='two'><div class='col'><table><tr><th>ENTITLEMENTS</th><th style='text-align:right'>AMOUNT</th></tr>
    <tr><td>BASE PAY</td><td style='text-align:right'>{money(base)}</td></tr>
    <tr><td>BAH (Housing)</td><td style='text-align:right'>{money(bah)}</td></tr>
    <tr><td>BAS (Subsistence)</td><td style='text-align:right'>{money(bas)}</td></tr>
    <tr><td style='font-weight:700'>TOTAL ENTITLEMENTS</td><td style='text-align:right;font-weight:700'>{money(d['gross'])}</td></tr></table></div>
    <div class='col'><table><tr><th>DEDUCTIONS</th><th style='text-align:right'>AMOUNT</th></tr>{ded_rows(d,L)}
    {row('TOTAL DEDUCTIONS',d['total_deductions'],None,True)}</table></div></div>
    {summary_html([('TOTAL ENTITLEMENTS',money(d['gross'])),('TOTAL DEDUCTIONS',money(d['total_deductions'])),('NET PAY','$'+money(d['net']))], accent)}
    <table><tr><th>SGLI COVERAGE</th><th style='text-align:right'>AMOUNT</th></tr>
    <tr><td>SGLI (Servicemembers Group Life)</td><td style='text-align:right'>${money(d['cov']['basic']['cov'])}</td></tr></table>
    <div style='margin-top:6px;font-size:10px;color:#777'>Synthetic test LES. Not a real military document.</div></body></html>"""

def render_contractor(prov,d,meta):
    slug,name,_,_,L = prov; accent,font = THEMES[slug]
    return f"""<!DOCTYPE html><html><head><meta charset='utf-8'><style>{base_css(accent,font)}</style></head><body>
    <div class='hdr'><div class='prov'>{html.escape(name)}</div><div class='co'>{html.escape(meta['employer'])} | Contractor Payment Statement (1099-NEC)</div></div>
    <table class='meta'><tr><td>Contractor: <b>{html.escape(meta['name'])}</b></td><td>Period: {meta['ps']}–{meta['pe']}</td><td>Payment Date: {meta['pd']}</td></tr></table>
    <table><tr><th>Earnings</th><th style='text-align:right'>Current</th><th style='text-align:right'>{html.escape(L['ytd'])}</th></tr>
    {row('Contract Services',d['gross'],d['gross']*d['ytd'])}{row(L['gross'],d['gross'],d['gross']*d['ytd'],True)}</table>
    <table><tr><th>Tax Withholding</th><th style='text-align:right'>Current</th></tr>
    <tr><td>Federal Withholding</td><td style='text-align:right'>0.00</td></tr>
    <tr><td>State Withholding</td><td style='text-align:right'>0.00</td></tr></table>
    {summary_html([(L['gross'],money(d['gross'])),(L['net'],'$'+money(d['net']))], accent)}
    <div style='margin-top:6px;font-size:10px;color:#777'>Synthetic 1099 statement. No taxes withheld; no employer benefits. Not a real document.</div></body></html>"""

RENDER = {"std":render_std,"public_sco":render_public_sco,"public_ps":render_std,
          "military":render_les,"contractor":render_contractor}

def ground_truth(prov,d,meta):
    slug,name,render,wc,L = prov; c=d["cov"]
    def prem(code):
        for k,a in d["bendeds"]:
            if k==code: return a
        return 0.0
    basic_label = L["basic_life"]
    is_sgli = wc=="military"
    gt={"provider":name,"provider_slug":slug,"worker_class":wc,
        "employee_name":meta["name"],"employer":meta["employer"],"pay_date":meta["pd"],
        "totals":{"gross_current":d["gross"],"total_deductions_current":d["total_deductions"],"net_current":d["net"]},
        "reconciliation":{"reconciles": (abs(d["gross"]-d["net"])<0.01) if d["contractor"]
                          else abs((d["gross"]-d["total_deductions"])-d["net"])<0.01},
        "coverage":{
          "basic_life":{"present":True,"label_on_stub":basic_label,
              "is_sgli":is_sgli,"coverage_amount":c["basic"]["cov"],"salary_multiple":c["basic"]["mult"],
              "employee_premium_current":(prem("SGLI") if is_sgli else prem("BASIC_LIFE")),
              "employer_paid": (prem("SGLI") if is_sgli else prem("BASIC_LIFE"))==0.0,
              "portable":False,"covers":"any cause of death"},
          "supplemental_life":{"present":c["supp"]["present"],
              "label_on_stub":(L["supp_life"] if c["supp"]["present"] and L["supp_life"] else None),
              "coverage_amount":c["supp"]["cov"],"employee_premium_current":prem("SUPP_LIFE")},
          "add":{"present":c["add"]["present"],"label_on_stub":(L["add"] if c["add"]["present"] and L["add"] else None),
              "coverage_amount":c["add"]["cov"] if c["add"]["present"] else 0,
              "employee_premium_current":prem("ADD"),
              "covers":"ACCIDENTAL death/dismemberment ONLY — $0 for illness",
              "warning":"Do not count AD&D as real life insurance."},
          "std":{"present":c["std"]["prem"]>0,"employee_premium_current":prem("STD")},
          "ltd":{"present":c["ltd"]["prem"]>0,"employee_premium_current":prem("LTD")},
          "gtl_imputed_income":c["gtl_imputed"],
          "wage_garnishment":c["garnish"],
        },
        "structural_flags":{"has_gtl_imputed":c["gtl_imputed"]>0,"has_garnishment":c["garnish"]>0,
            "retirement_type":("pension" if wc in("public","military") else ("none" if d["contractor"] else "401k")),
            "no_tax_withholding":d["contractor"]}}
    return gt

def convert(hp,outdir):
    subprocess.run(["soffice","--headless","--convert-to","pdf","--outdir",outdir,hp],
                   check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,timeout=120)
    pdf=os.path.join(outdir,os.path.splitext(os.path.basename(hp))[0]+".pdf")
    subprocess.run(["pdftoppm","-png","-r","110","-singlefile",pdf,os.path.join(outdir,"stub")],
                   check=True,timeout=60)

def main():
    if os.path.exists(OUT): shutil.rmtree(OUT)
    os.makedirs(OUT); index=[]
    for i,prov in enumerate(P):
        slug,name,render,wc,L = prov
        annual=random.choice([42000,48000,55000,62000,74000,88000,96000,115000,132000])
        with_gtl = random.random()<0.4
        with_garn = random.random()<0.2
        d=make_financials(annual,worker_class=wc,with_gtl=with_gtl,with_garnish=with_garn)
        meta={"name":NAMES[i%len(NAMES)],"employer":EMPLOYERS[i%len(EMPLOYERS)],
              "id":f"{random.randint(10000,99999)}","ps":"2026-06-01","pe":"2026-06-14","pd":"2026-06-19"}
        dd=os.path.join(OUT,slug); os.makedirs(dd)
        hp=os.path.join(dd,"stub.html")
        with open(hp,"w") as f: f.write(RENDER[render](prov,d,meta))
        gt=ground_truth(prov,d,meta)
        with open(os.path.join(dd,"ground_truth.json"),"w") as f: json.dump(gt,f,indent=2)
        ok=True
        try: convert(hp,dd)
        except Exception as e: ok=False; print(f"  ! {slug}: {e}")
        index.append({"slug":slug,"provider":name,"worker_class":wc,"annual":annual,
                      "net":d["net"],"reconciles":gt["reconciliation"]["reconciles"],
                      "has_gtl":gt["structural_flags"]["has_gtl_imputed"],
                      "has_garnish":gt["structural_flags"]["has_garnishment"],"rendered":ok})
        print(f"[{i+1:2}/{len(P)}] {name:42} {wc:10} net=${money(d['net']):>10} {'ok' if ok else 'HTML-only'}")
    with open(os.path.join(OUT,"INDEX.json"),"w") as f: json.dump(index,f,indent=2)
    print(f"\nDone. {len(index)} stubs -> {OUT}")

if __name__=="__main__": main()
