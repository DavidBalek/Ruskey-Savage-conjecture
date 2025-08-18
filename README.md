# Ruskey-Savage conjecture
**Ruskey-Savage Conjecture (F.Ruskey, C.Savage, 1993)**: Hyperkrychle dimenze $n$ je graf, jehož vrcholy jsou všechny $n$-bitové řetězce, přičemž hrany vedou mezi vrcholy lišící se v jediném bitu. Podle stále otevřené hypotézy lze pro $n \geq 2$ každé párování (množina neprotínajících se hran) v tomto grafu rozšířit na hamiltonovskou kružnici (každým vrcholem prochází právě jednou). Tento program testuje tuto hypotézu pro malá $n$.

## Jak program spustit?
1. Spusťte SWI‑Prolog:
    
    `swipl`


2. Načtěte soubor:

    `[ruskey_savage].`

3. Spuťte hlavní predikát pro malá čísla $n$ (2, 3, ...) dimenze hyperkrychle:
    
    `ruskey_savage(3).`

## Výstup programu:
Program vypíše v případě **úspěšného** rozšíření všech párování na hamiltonovskou kružnici:

* *Ruskey-Savage hypothesis HOLDS for number of vertices: $n$*
* Seznam všech hran hyperkrychle ve formátu dvojice dekadických čísel odpovídající bitové reprezentaci vrcholů
* Seznam dvojic párování -> odpovídající hamiltonovský cyklus

## Jak to funguje?
### Generování vrcholů a hran:
Nejprve `generate_bitarray/2` generuje všechny bitové řetězce délky $n$, tedy vrcholy hyperkrychle. Pomocí něj `vertices/2` všechny tyto řetězce posbírá do jednoho seznamu.
Hrany jsou vytvořeny pomocí `one_bit_difference/2` a `edge/2`, které vytvoří hrany, pokud je mezi 2 vrcholy rozdíl právě jednoho bitu. Tyto hrany shromáždí do jednoho seznamu `edges/2`. Je důležité, že hrany jsou neorientované, tedy predikáty zajišťují neduplikování hran. 

Pro lepší čitelnost jsou k dispozici predikáty `vertices_to_number/2` a `edges_to_number/2`, které vrcholy respektive hrany převádí z bitových reprezentací do dekadických.


### Párování:
Zde si nejprve musíme ujasnit teoretické základy, abychom mohli pokračovat. V této části se snažíme hledat **maximální párování co do inkluze** (ne tedy největší párování) a následně na nich hledáme rozšíření na hamiltonovský cyklus. 

Vynechat nemaximální párování je možné, neboť jestliže párování $M$ není maximální musí být podmnožinou nějakého maximálního, $M \subseteq M_{max}$. Tedy i hamiltonovská kružnice $C$ obsahující maximální párování, $M_{max} \subseteq C$, musí obsahovat i naše nemaximální, $M \subseteq C$ (Q.E.D. :)). Takže stačí prozkoumávat jen maximlní párování pro zjištění platnosti hypotézy. Všimněme si, že podobnou věc nelze dokázat pro největší párování. Nyní tedy k provedení v kódu. 

`find_matching/4` staví vrcholově disjunkní množiny hran, tedy párování, a `is_matching_maximal/2` kontroluje, že nelze přidat žádnou další hranu při zachování disjunknosti vrcholů, tedy, že jde o maximální párování. Nakonec `maximal_matching/2` tyto dva predikáty spojí, a generuje tak maximální párování a nakonec `maximal_matchings/2` sesbírá všechna maximální párování do seznamu.

### Hledání hamiltonovských kružnic:
Zde klíčový predikát `has_hamilton_cycle/7` provádí postupné stavění hamiltonovského cyklu po hranách, které zahrnuje všechny hrany v daném párování jako povinné. Postupně se přesouvá přes všechny vrcholy a přiávání hran provádí 2 způsoby:
* pokud se nachází ve vrcholu, ze kterého vede hrana párování, přidá právě ji  
* jinak nedeterministicky přidá libovolnou hranu z vrcholu, kde se nachází

Nakonec, predikát `hamiltonian_cycle/4` jen volá předchozí predikát na všechna nalezená maximální párování.


### A jak to vše propojit?
Hlavním predikátem je `ruskey_savage/1`, který kombinuje všechny dosud předvedené predikáty, tedy nejprve vygeneruje vrcholy a hrany pro $n$-dimenzionální hyperkrychly, následně všechan maximální párování a nakonec tato párování otestuje, jestli jsou rozšířitelná na hamiltonovský cyklus.

# Výsledky
Program ověřil, že Ruskey-Savage conjecture je platná pro dimenzi $n \in \{2, 3, 4\}$, pro $n = 5$ si program v mém případě asi po 20 minutách běhu nevystačí s pamětí. Výsledky odpovídají aktuálně znamým výsledkům, tedy, že hypotéza [platí](http://www.openproblemgarden.org/op/matchings_extends_to_hamilton_cycles_in_hypercubes) pro dimenzi až 4, pro větší čísla není výsledek jistý.