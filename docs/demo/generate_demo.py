import json, datetime as dt
L=lambda x: int(round(x*100))   # lira -> kurus
tx=[]; n=[0]
def add(kind,date,amount,**k):
    n[0]+=1; t=dict(id=f"t{n[0]:04d}",kind=kind,date=date,amount=L(amount)); t.update(k); tx.append(t); return t
D=lambda m,d,h="12:00": f"2026-{m:02d}-{d:02d}T{h}"
MONTHS=range(3,12)   # Mar..Nov 2026 ; Nov is current, demo clock 2026-11-16T20:15
recurring=[ # id,name,amount,day,category,linkedDebt
 ("r1","Insurance",1500,3,"bills.insurance",None),("r2","Internet",600,8,"bills.internet",None),
 ("r3","Gym",900,9,"sports",None),("r4","Electricity",1000,12,"bills",None),
 ("r5","Loan",2100,18,"bills.loan","d1"),("r6","Phone plan",450,22,"bills.phone",None),
 ("r7","Netflix",450,25,"fun",None),("r8","Rent",5000,28,"home.rent",None)]
# everyday spending per closed month (budget accounts) : list of (day,cat,merchant,amount,account)
food={3:3800,4:4200,5:4000,6:4100,7:4800,8:3900,9:4300,10:3600}
def month_spend(m):
    f=food[m]; g=round(f*0.58); r=round(f*0.30); c=f-g-r
    return [(4,"food.groceries","Migros",g*0.55,"main"),(11,"food.groceries","BİM",g*0.45,"cash"),
            (14,"food.restaurants","Dinner out",r,"main"),(6,"food.coffee","Coffee",c,"cash"),
            (5,"transport.fuel","Fuel",900,"main"),(15,"transport.public","İstanbulkart",500,"cash"),
            (17,"health","Pharmacy",450 if m%2 else 750,"main"),
            (20,"shopping","Clothes" if m%2 else "Home items",1050,"main"),
            (21,"fun","Cinema",400,"main"),(19,"personal_care","Barber",250,"cash")]
lap={5:900,6:900,7:900,8:900,9:900,10:900,11:1000}
efm={3:1500,4:1500,5:1500,6:1500,7:1500,8:1500,9:1500,10:1800,11:1800}
efday={9:(1,"09:30"),10:(2,"09:30"),11:(10,"20:00")}
# opening balances on 1 Mar 2026 00:00 (solved below)
OB={}
add("opening_balance",D(3,1,"00:00"),0,to="main",note=None); ob_main=tx[-1]
add("opening_balance",D(3,1,"00:00"),0,to="cash"); ob_cash=tx[-1]
add("opening_balance",D(3,1,"00:00"),0,to="savings"); ob_sav=tx[-1]
budget_add={}
for m in MONTHS:
    cur = m==11
    add("income",D(m,1,"09:00"),28000,to="main",category="salary",merchant="Salary",countInBudget=False)
    # recurring payments
    for rid,name,amt,day,cat,debt in recurring:
        if rid=="r5" and m<3: continue
        if cur and day>16: continue      # upcoming
        add("expense",D(m,day,"10:00" if name!="Electricity" else "19:00"),amt,frm="main",category=cat,merchant=name,recurringId=rid,occurrence=f"2026-{m:02d}",debtId=debt)
    # goals
    d,h=efday.get(m,(2,"09:30")); add("transfer",D(m,d,h),efm[m],frm="main",to="g_emergency",note="Monthly top-up" if cur else None)
    if m in lap: add("transfer",D(m,3,"09:40"),lap[m],frm="main",to="g_laptop")
    # ATM main->cash
    add("transfer",D(m,2,"18:00"),2000 if not cur else 1000,frm="main",to="cash",note="ATM")
    if not cur:
        for day,cat,mer,amt,acc in month_spend(m):
            add("expense",D(m,day,"13:00"),round(amt,2),frm=acc,category=cat,merchant=mer)
# November everyday spending (exact design numbers)
nov=[(3,"food.groceries","BİM",457.20,"cash","12:30"),(5,"food.coffee","Coffee",155,"cash","09:15"),
     (5,"transport.public","İstanbulkart",400,"cash","08:20"),(7,"transport","Taxi",250,"main","23:10"),
     (4,"health","Dentist check-up",680,"main","15:00"),(6,"shopping","Winter jacket",1000,"main","17:30"),
     (7,"food.restaurants","Dinner with friends",650,"main","21:00"),(8,"food.groceries","A101",600,"main","19:10"),
     (9,"food.restaurants","Lunch",250,"main","13:20"),
     (12,"transport.fuel","Fuel",850,"main","08:40"),(12,"health","Pharmacy",320,"main","18:05"),
     (13,"food.coffee","Coffee",145,"cash","09:10")]
for day,cat,mer,amt,acc,h in nov: add("expense",D(11,day,h),amt,frm=acc,category=cat,merchant=mer)
migros=add("expense",D(11,13,"18:42"),642.80,frm="main",category="food.groceries",merchant="Migros",note="Weekly shopping",
    receipt=dict(items=[["Milk 1L",42.50],["Bread",12.00],["Chocolate bar",38.40],["Olive oil 1L",289.90],["Cheese 500g",260.00]]))
for it in migros["receipt"]["items"]: it[1]=L(it[1])
# wallet
add("transfer",D(11,9,"11:00"),5000,frm="other",to="w_robot",note="Bank loan for the robot")
add("expense",D(11,10,"16:00"),780,frm="w_robot",category="shopping.parts",merchant="Servo motors")
# debts: owed to me
add("lend",D(9,20,"14:00"),1000,frm="main",debtId="d4",merchant="Lent to Yusuf")
add("debt_receive",D(10,15,"12:00"),400,to="main",debtId="d4",countInBudget=True,merchant="Yusuf paid back")
add("lend",D(11,2,"20:00"),1500,frm="savings",debtId="d3",merchant="Lent to Ahmet")
# brother loan came in via Other
add("transfer",D(10,5,"10:00"),3000,frm="other",to="main",countInBudget=False,note="Borrowed from brother")
# month-end leftovers & savings usage (computed)
def period(m): return (D(m,1,"00:00"), D(m+1,1,"00:00") if m<12 else "2027")
BUD={"main","cash"}; GOALS={"g_emergency","g_laptop","g_netherlands"}
def figures(m,txs):
    a,b=period(m); fb=sv=sp=add_=0
    for t in txs:
        if not(a<=t["date"]<b): continue
        k=t["kind"]
        if k=="expense" and t.get("frm") in BUD:
            if t.get("recurringId"): fb+=t["amount"]
            else: sp+=t["amount"]
        if k in("transfer","month_end") and t.get("frm") in BUD and t.get("to") in GOALS|{"savings"}: sv+=t["amount"]
        if k=="transfer" and t.get("frm") in BUD and t.get("to")=="other": sp+=t["amount"]
        if k=="transfer" and t.get("frm") in BUD and str(t.get("to")).startswith("w_"): sp+=t["amount"]
        if k=="lend" and t.get("frm") in BUD: sp+=t["amount"]
        if k=="debt_pay" and t.get("frm") in BUD: sp+=t["amount"]
        if t.get("countInBudget") and t.get("to") in BUD and k!="income": add_+=t["amount"]
        if k=="income" and t.get("countInBudget") and t.get("to") in BUD: add_+=t["amount"]
    if m==11:
        for rid,name,amt,day,cat,debt in recurring:
            if day>16: fb+=L(amt)
    budget=L(28000)+add_
    return dict(budget=budget,fixed=fb,saved=sv,spent=sp,used=fb+sv+sp,remaining=budget-fb-sv-sp)
leftover_to_ef_total=0
for m in range(3,11):
    f=figures(m,tx); lo=f["remaining"]
    last=(dt.date(2026,m+1,1)-dt.timedelta(days=1)).day
    if lo>0:
        n[0]+=1; tx.append(dict(id=f"t{n[0]:04d}",kind="month_end",date=D(m,last,"23:59"),amount=lo,frm="main",to="savings",note="Month-end leftover",system=True))
savings_expenses=[(8,10,"fun","Summer holiday",1500000),(9,14,"shopping","New phone",1200000),(10,24,"home","Washing machine",1000000),(10,31,"transport","Winter tyres",None)]
def bal(acc,txs):
    s=0
    for t in txs:
        if t.get("to")==acc and t["kind"] in("opening_balance","income","transfer","month_end","debt_receive"): s+=t["amount"]
        if t.get("frm")==acc and t["kind"] in("expense","transfer","month_end","lend","debt_pay"): s-=t["amount"]
    return s
# goals: EF needs 18.500 total; Laptop 6.400
ef_from_main=sum(L(v) for v in efm.values()); need_ef=L(18500)-ef_from_main
lap_main=sum(L(v) for v in lap.values()); assert lap_main==L(6400),lap_main
# Savings -> EF on 31 Oct and 30 Jun
n[0]+=1; tx.append(dict(id=f"t{n[0]:04d}",kind="transfer",date=D(6,30,"23:59"),amount=need_ef//2,frm="savings",to="g_emergency",note=None))
n[0]+=1; tx.append(dict(id=f"t{n[0]:04d}",kind="transfer",date=D(10,31,"23:59"),amount=need_ef-need_ef//2,frm="savings",to="g_emergency",note=None))
# savings expenses absorb the rest so Savings ends at 0 (amounts solved, rounded)
total_in=sum(t["amount"] for t in tx if t.get("to")=="savings" and t["kind"]=="month_end")
out_fixed=need_ef+L(1500)
rest=total_in-out_fixed
for m,d,cat,mer,a in savings_expenses:
    if a is None: a=rest-sum(x[4] for x in savings_expenses if x[4])
    n[0]+=1; tx.append(dict(id=f"t{n[0]:04d}",kind="expense",date=D(m,d,"23:59" if (m,d)==(10,31) else "14:00"),amount=int(a),frm="savings",category=cat,merchant=mer))
# solve opening balances
for ob,acc,target in((ob_main,"main",2148040),(ob_cash,"cash",183500),(ob_sav,"savings",0)):
    ob["amount"]=target-bal(acc,tx)
tx.sort(key=lambda t:(t["date"],t["id"]))
# ---- checks ----
f=figures(11,tx)
chk={"budget":2800000,"fixed":1200000,"saved":280000,"spent":640000,"used":2120000,"remaining":680000}
for k,v in chk.items(): assert f[k]==v,(k,f[k],v)
B={a:bal(a,tx) for a in["main","cash","savings","g_emergency","g_laptop","g_netherlands","w_robot"]}
assert B["main"]==2148040 and B["cash"]==183500 and B["savings"]==0, B
assert B["g_emergency"]==1850000 and B["g_laptop"]==640000 and B["w_robot"]==422000, B
assert sum(B[a] for a in["main","cash","savings","g_emergency","g_laptop","g_netherlands"])==4821540
for acc,v in B.items(): pass
# category totals Nov
def cat_sum(prefix,m=11):
    a,b=period(m); return sum(t["amount"] for t in tx if t["kind"]=="expense" and t.get("frm") in BUD and not t.get("recurringId") and a<=t["date"]<b and t["category"].split(".")[0]==prefix)
cs={c:cat_sum(c) for c in["food","transport","health","shopping"]}
assert cs=={"food":290000,"transport":150000,"health":100000,"shopping":100000},cs
sub=lambda s: sum(t["amount"] for t in tx if t["kind"]=="expense" and t.get("frm") in BUD and t["date"]>=D(11,1,"00:00") and t["category"]==s)
assert (sub("food.groceries"),sub("food.restaurants"),sub("food.coffee"))==(170000,90000,30000)
assert sum(x[1] for x in migros["receipt"]["items"])==64280
# weekly 10-16 Nov
wk=[t for t in tx if D(11,10,"00:00")<=t["date"]<D(11,17,"00:00") and t["kind"]=="expense" and t.get("frm") in BUD]
assert sum(t["amount"] for t in wk)==295780, sum(t["amount"] for t in wk)
for t in tx:
    if t["kind"]=="opening_balance": assert t["amount"]>=0,t
for m in range(3,11):
    for acc in("main","cash","savings"):
        pass
# never negative balance at any time for budget/savings accounts
run={}
for t in tx:
    if t.get("to"): run[t["to"]]=run.get(t["to"],0)+t["amount"] if t["kind"] in("opening_balance","income","transfer","month_end","debt_receive") else run.get(t["to"],0)
    if t.get("frm") and t["kind"] in("expense","transfer","month_end","lend","debt_pay"): run[t["frm"]]=run.get(t["frm"],0)-t["amount"]
    for a in("main","cash","savings"):
        assert run.get(a,0)>=0,(a,t,run.get(a))
hist=[(m,figures(m,tx)) for m in range(3,12)]
ref=dict(
 accounts=[dict(id="main",type="main",name="Main bank",icon="bank",sort=0),dict(id="cash",type="cash",name="Cash",icon="cashWallet",sort=1),
   dict(id="savings",type="savings",name="Savings",icon="savingsJar",sort=2),dict(id="other",type="other",name="Other",icon="moreDots",sort=99)],
 goals=[dict(id="g_emergency",name="Emergency fund",icon="shield",target=L(60000),targetDate="2028-06",sort=0,created="2026-03-01"),
   dict(id="g_laptop",name="Laptop",icon="laptop",target=L(30000),targetDate=None,sort=1,created="2026-05-01"),
   dict(id="g_netherlands",name="Netherlands move",icon="plane",target=L(150000),targetDate="2028-09",sort=2,created="2026-10-10")],
 wallets=[dict(id="w_robot",name="Robot project",icon="robotWallet",created="2026-11-09",fundingTx="(transfer other->w_robot 9 Nov)")],
 categories=dict(expense=[
   ["food","Food","food","forest",L(4500),[["food.groceries","Groceries"],["food.restaurants","Restaurants"],["food.coffee","Coffee"]]],
   ["transport","Transport","car","slate",L(2000),[["transport.fuel","Fuel"],["transport.public","Public transport"]]],
   ["home","Home","house","olive",None,[["home.rent","Rent"]]],
   ["shopping","Shopping","bag","plum",L(1100),[["shopping.parts","Parts"]]],
   ["health","Health","heart","clay",L(1500),[]],
   ["personal_care","Personal care","bottle","sage",None,[]],
   ["bills","Bills","receipt","sand",None,[["bills.insurance","Insurance"],["bills.internet","Internet"],["bills.loan","Loan"],["bills.phone","Phone"]]],
   ["sports","Sports","dumbbell","teal",None,[]],["education","Education","graduation","indigo",None,[]],
   ["gifts","Gifts","gift","rose",None,[]],["fun","Fun","tv","brown",None,[]],["other","Other","moreDots","stone",None,[]]],
  income=[["salary","Salary","briefcase","forest"],["freelance","Freelance","laptop","slate"],["bonus","Bonus","star","ochre"],
   ["gifts_in","Gifts","gift","rose"],["refund","Refund","refund","sage"],["interest","Interest","percent","indigo"],
   ["rental","Rental","house","olive"],["sales","Sales","salesTag","copper"],["allowance","Allowance","cashWallet","teal"]]),
 recurring=[dict(id=r[0],name=r[1],amount=L(r[2]),repeat="monthly",day=r[3],category=r[4],paidFrom="main",remind=True,debtId=r[5],start="2026-03-01") for r in recurring],
 debts=[dict(id="d1",kind="owe",person="Bank loan",icon="bank",total=L(42000),dueDate=None,installments=True,recurringId="r5",note=None,created="2026-02-18"),
   dict(id="d2",kind="owe",person="Brother",icon="person",total=L(3000),dueDate=None,installments=False,note="Personal",created="2026-10-05"),
   dict(id="d3",kind="owed",person="Ahmet",icon="person",total=L(1500),dueDate="2026-11-30",lentTx="lend 2 Nov from savings",created="2026-11-02"),
   dict(id="d4",kind="owed",person="Yusuf",icon="person",total=L(1000),dueDate=None,lentTx="lend 20 Sep from main",created="2026-09-20")],
 periods=[dict(start=f"2026-{m:02d}-01",baseBudget=L(28000)) for m in range(3,12)],
 categoryRules=[dict(match="KRM 250",category="personal_care",source="demo")][:0],
 settings=dict(appLock=True,reminders=True,hideAmounts=False,backupLast="today (display only)"),
 demoReceipt=dict(merchant="Migros",date="2026-11-16T18:42",total=L(642.80),paidFrom="main",
   items=[dict(name="Milk 1L",price=L(42.50),category="food.groceries",confidence="sure"),
          dict(name="Bread",price=L(12.00),category="food.groceries",confidence="sure"),
          dict(name="Shampoo 500ml",price=L(189.90),category="personal_care",confidence="check"),
          dict(name="Chocolate bar",price=L(38.40),category="food",confidence="sure"),
          dict(name="KRM 250",price=L(360.00),category=None,confidence="needs_you")],
   mismatchVariant=dict(receiptTotal=L(700.00),note="ReceiptMismatch board: same items, printed total 700,00")))
assert sum(i["price"] for i in ref["demoReceipt"]["items"])==L(642.80)
out=dict(meta=dict(version=1,clock="2026-11-16T20:15",userName="Salaheddine",monthStartDay=1,currency="TRY",language=None,theme="system"),
 reference=ref, transactions=tx)
json.dump(out,open("demo_dataset.json","w"),ensure_ascii=False,indent=1)
print("OK",len(tx),"tx"); print({k:v/100 for k,v in B.items()})
print("openings",[ (t["to"],t["amount"]/100) for t in tx if t["kind"]=="opening_balance"])
for m,f in hist: print(m,{k:v/100 for k,v in f.items()})
print("food by month",[food.get(m) for m in range(6,11)],"nov",cs["food"]/100)
print("savings exp",[(t["merchant"],t["amount"]/100) for t in tx if t.get("frm")=="savings" and t["kind"]=="expense"], need_ef/100)
