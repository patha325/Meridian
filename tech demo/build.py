from pathlib import Path
src=Path('index.html').read_text()
for f in ['three.min.js','game.js','audio.js','voyage.js','sector.js','combat.js']:
 src=src.replace('<script src="'+f+'"></script>', '<script>\n'+Path(f).read_text()+'\n</script>')
Path('Meridian-0.5.html').write_text(src+'\n<!--'+Path('LICENSE-three').read_text()+'-->')
