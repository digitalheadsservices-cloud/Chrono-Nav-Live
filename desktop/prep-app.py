h=open('../index.html').read()
link='<link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@500;700;800&family=Share+Tech+Mono&family=Inter:wght@400;500;600&display=swap" rel="stylesheet">'
assert h.count(link)==1
h=h.replace(link,'<link href="fonts.css" rel="stylesheet">').replace('<link rel="preconnect" href="https://fonts.googleapis.com">\n','').replace('<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>\n','')
open('app/index.html','w').write(h); print('app copy updated')
