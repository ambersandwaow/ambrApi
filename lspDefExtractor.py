#i prob shouldve made this do the program after each input huh
#oh well ig

import os

count = 0
yuh = True
imp = []

while yuh:
    ahh = input('path of file to open or "done" to start the program\n')
    if ahh == 'done':
        yuh = False
    imp.append(ahh)

op = open('lspDef.lua', 'a')
#removes annoying error popups
op.write('---@diagnostic disable: missing-return\n')

for a in range(len(imp) - 1):
    strih = ''
    fil = open(imp[a], 'r')
    f = fil.read()
    for char in f:
        if char == ' ':
            count += 1
        if count < 4:
            strih += char
            if char != ' ':
                count = 0
        if char == '\n':
            count = 0
    strih += '\n\n'
    fil.close()
    op.write(strih)
    print('wrote from '+imp[a]+'\n')

op.close()
print('\ndone!\n\nin lspDef.lua right click and press "format document"\n(requires the lua extention)')