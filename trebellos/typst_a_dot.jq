def filtro:
    .[].value | "\(.concepto | @json) -- \(.relacionado[] | @json);"
;

def typst_a_dot(datos):
    "strict graph grafo {",
    "layout=sfdp;",
    (datos | filtro),
    "}"
;
typst_a_dot(.)
