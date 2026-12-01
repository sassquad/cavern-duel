1 REM >!RunImage
2 REM Cavern Duel
3 REM Version 1.44 (1st December 2026)
4 REM Copyright held by authors. Distribute freely, but do not alter any internal files!
5 REM Written by Graeme and Stephen Scott © 1994-2026
6 REM See documentation for contact details
7 version$="Version 1.44 (1st December 2026)":LIBRARY "<CavenDuel$Dir>.Screen":PROCscr_init
8 ON ERROR ON ERROR OFF:PROCscr_error:SYS "Hourglass_Off":REPORT:PRINT" at line ";ERL:IF GET:PROCtidy:END
9 quiet%=FALSE:LIBRARY "<CavenDuel$Dir>.Net":PROCnet_init:SYS "OS_Byte",229,1: REM Load network play, disable Escape
10 PROCarrays
11 PROCinitgrab
12 PROCkeysinit:REM The players' keys, as saved last time
13 :
14 PROCscr_open
16 OFF
17 PROCcolours(1)
18 PROCintro
19 PROCmenu
20 :
21 REPEAT
22 PROCdronening
23 PROCmouse
24 UNTIL end
25 PROCtidy
26 END
27 :
28 DEF PROCarrays
29 DIM block% 64,scale% 15,cave% 16404:cavesize%=16384
30 DIM fname$(25)
31 DIM screen$(7,3,16,16)
32 DIM YOUX(2),YOUY(2),pad%(2)
33 DIM move(2)
34 DIM dire$(2)
35 DIM anim(2)
36 DIM screenx(2),screeny(2)
37 DIM energy(2),shield(2),weapon$(2),reduce_shield(2)
38 DIM fire1range(16),fire2range(16)
39 DIM activbul(16),activdos(16)
40 DIM firefr1(16),firefr2(16)
41 DIM fire1x(16),fire1y(16),fire1scx(16),fire1scy(16),fire1dir(16)
42 DIM fire2x(16),fire2y(16),fire2scx(16),fire2scy(16),fire2dir(16)
43 DIM teletoscx(20),teletoscy(20),teletox(20),teletoy(20)
44 DIM tscx(20),tscy(20),tx(20),ty(20)
45 DIM obj_remem$(200)
46 DIM obj_scx(200),obj_scy(200),obj_x(200),obj_y(200)
47 foodval=50
48 weapval=20
49 televal=5
50 shldval=10
51 numofobjs=0
52 dodrone=0
53 ENDPROC
54
55 DEF PROCinitgrab
56 g$="g1":gg$="g2":size%=43000
57 DIM grab% size%,grabtwo% size%
58 grab%!0=size%:grabtwo%!0=size%
59 grab%!8=16:grabtwo%!8=16
60 SYS 46,&109,grab%
61 SYS 46,&109,grabtwo%
62 REM Each player's half of the picture is copied into these, to draw over every frame
65 ENDPROC
66 :
126 :
127 DEF PROCcolours(pal%)
128 CASE pal% OF
129 WHEN 1: REM Title screen palette
130 PROCscr_colour(0,255,255,255)
131 PROCscr_colour(1,221,221,221)
132 PROCscr_colour(2,187,187,187)
133 PROCscr_colour(3,153,153,153)
134 PROCscr_colour(4,119,119,119)
135 PROCscr_colour(5,85,85,85)
136 PROCscr_colour(6,51,51,51)
137 PROCscr_colour(7,0,0,0)
138 PROCscr_colour(8,0,68,153)
139 PROCscr_colour(9,238,0,0)
140 PROCscr_colour(10,0,204,0)
141 PROCscr_colour(11,221,0,0)
142 PROCscr_colour(12,238,238,187)
143 PROCscr_colour(13,85,136,0)
144 PROCscr_colour(14,255,187,0)
145 PROCscr_colour(15,0,187,255)
146 WHEN 2: REM Ingame palette
147 PROCscr_colour(0,255,255,255)
148 PROCscr_colour(1,221,221,221)
149 PROCscr_colour(2,187,187,187)
150 PROCscr_colour(3,136,136,136)
151 PROCscr_colour(4,85,85,85)
152 PROCscr_colour(5,255,255,0)
153 PROCscr_colour(6,221,0,221)
154 PROCscr_colour(7,0,0,0)
155 PROCscr_colour(8,170,119,0)
156 PROCscr_colour(9,204,0,0)
157 PROCscr_colour(10,0,204,0)
158 PROCscr_colour(11,102,0,187)
159 PROCscr_colour(12,136,68,0)
160 PROCscr_colour(13,170,0,0)
161 PROCscr_colour(14,0,170,0)
162 PROCscr_colour(15,0,255,255)
163 WHEN 3: REM Menu palette
164 PROCscr_colour(0,240,240,240)
165 PROCscr_colour(1,208,208,208)
166 PROCscr_colour(2,176,176,176)
167 PROCscr_colour(3,144,144,144)
168 PROCscr_colour(4,112,112,112)
169 PROCscr_colour(5,80,80,80)
170 PROCscr_colour(6,48,48,48)
171 PROCscr_colour(7,0,0,0)
172 PROCscr_colour(8,0,96,0)
173 PROCscr_colour(9,224,224,0)
174 PROCscr_colour(10,0,192,0)
175 PROCscr_colour(11,208,0,0)
176 PROCscr_colour(12,224,224,176)
177 PROCscr_colour(13,80,128,0)
178 PROCscr_colour(14,240,176,0)
179 PROCscr_colour(15,160,0,0)
180 ENDCASE
181 ENDPROC
182 :
183 DEF PROCintro
184 REM 6th-7th August, 1994
185 skip%=FALSE
186 SYS "OS_File",5,"CavenDuel:Graphics.IntroSprs" TO ,,,,room%
187 DIM sprites% room%+32
188 !sprites%=room%+32
189 sprites%!4=0
190 sprites%!8=16
191 sprites%!12=16
192 SYS 46,&10A,sprites%,"CavenDuel:Graphics.IntroSprs"
193 SYS "Hourglass_Off"
194 MOUSE OFF
195 SYS 46,&122,sprites%,"title",0,0,0
196 COLOUR135:COLOUR11:OFF
197 PRINT TAB(23,24)"© Graeme & Stephen Scott 1994-2026.":PRINT TAB(24,30);version$:PROCscr_show
198 PROCloadsprites("CavenDuel:Graphics.GameSprs")
199 PROCloadscreens("<Game$Path>")
200 VOICES 8:PROCscr_fade:PROCclearbanks
201 ENDPROC
202 :
203 DEF PROCwait(T)
204 LOCAL x%,y%,b%
205 M=FALSE
206 T%=TIME
207 REPEAT PROCscr_mouse(x%,y%,b%)
208 IF b%<>0skip%=TRUE
209 UNTIL TIME>T%+T ORskip%
210 ENDPROC
211 ::
212 DEF PROCloadscreens(filename$)
213 numofobjs=0:x=0:y=15:scrx=0:scry=0:telenum%=0
214 channel=OPENIN filename$:a$=""
215 a$=CHR$(BGET#channel)
216 REPEAT
217 y=15
218 REPEAT:IF dodrone=1 THEN PROCdronening
219 a$=CHR$(BGET#channel)
220 CASE a$ OF
221 WHEN "A":a$="12"
222 WHEN "B":a$="11"
223 WHEN "C":a$="10"
224 WHEN "D":a$="13"
225 WHEN "E":a$="14"
226 WHEN "F":a$="15"
227 WHEN "G":a$="16"
228 WHEN "H":a$="19"
229 WHEN "P":screenx(1)=scrx:screeny(1)=scry:YOUX(1)=x:YOUY(1)=y:remem1sx=screenx(1):remem1sy=screeny(1):remem1x=YOUX(1):remem1y=YOUY(1):a$="0"
230 WHEN "Q":screenx(2)=scrx:screeny(2)=scry:YOUX(2)=x:YOUY(2)=y:rememdossx=screenx(2):rememdossy=screeny(2):rememdosx=YOUX(2):rememdosy=YOUY(2):a$="0"
231 ENDCASE
232 screen$(scrx,scry,x,y)=a$:REM VDU5:PROCshadow("Map ("+STR$(scrx)+","+STR$(scry)+","+STR$(x)+","+STR$(y)+")",12*32,70,14,8):VDU4
233 CASE a$ OF
234 WHEN "7" :telenum%=telenum%+1:PROCreadteleport
235 WHEN "10","11","12","13","14","15":numofobjs+=1:PROCremobject
236 ENDCASE
237 x+=1:IF x>15 THEN x=0:y-=1
238 UNTIL y<0
239 a$=CHR$(BGET#channel)
240 IF a$<>"-" THEN SYS "XOS_CLI","Close":VDU7:END
241 scry+=1:IF scry>3 THEN scry=0:scrx+=1
242 UNTIL scrx>7
243 SYS "XOS_CLI","Close"
244 ENDPROC
245 :
246 DEF PROCreadteleport
247 IF telenum%>20 THEN ENDPROC
248 t1$=CHR$(BGET#channel):t2$=CHR$(BGET#channel)
249 t3$=CHR$(BGET#channel):t4$=CHR$(BGET#channel)
250 teletoscx(telenum%)=ASC(t1$)-65:teletoscy(telenum%)=ASC(t2$)-65
251 teletox(telenum%)=ASC(t3$)-65:teletoy(telenum%)=ASC(t4$)-65
252 tscx(telenum%)=scrx:tscy(telenum%)=scry
253 tx(telenum%)=x:ty(telenum%)=y
254 ENDPROC
255 :
256 DEF PROCremobject
257 IF numofobjs>200 THEN VDU7:ENDPROC
258 obj_remem$(numofobjs)=a$
259 obj_scx(numofobjs)=scrx:obj_scy(numofobjs)=scry
260 obj_x(numofobjs)=x:obj_y(numofobjs)=y
261 ENDPROC
262 :
263 DEF PROCloadsprites(S$)
264 SYS "OS_File",5,S$ TO ,,,,size%
265 DIM area% size%+32
266 area%!0=size%+32:area%!4=0:area%!8=16:area%!12=16
267 SYS 46,&109,area%
268 SYS 46,&10A,area%,S$
269 DIM B%(26)
270 PROCset("0",B%(0),h%,w%)
271 PROCset("1",B%(1),h%,w%)
272 PROCset("2",B%(2),h%,w%)
273 PROCset("3",B%(3),h%,w%)
274 PROCset("5",B%(5),h%,w%)
275 PROCset("6",B%(6),h%,w%)
276 PROCset("7",B%(7),h%,w%)
277 PROCset("8",B%(8),h%,w%)
278 PROCset("9",B%(9),h%,w%)
279 PROCset("10",B%(10),h%,w%)
280 PROCset("11",B%(11),h%,w%)
281 PROCset("12",B%(12),h%,w%)
282 PROCset("13",B%(13),h%,w%)
283 PROCset("14",B%(14),h%,w%)
284 PROCset("15",B%(15),h%,w%)
285 PROCset("16",B%(16),h%,w%)
286 PROCset("19",B%(19),h%,w%)
287 PROCset("wep0",B%(20),h%,w%)
288 PROCset("wep1",B%(21),h%,w%)
289 PROCset("wep2",B%(22),h%,w%)
290 PROCset("wep3",B%(23),h%,w%)
291 PROCset("wep4",B%(24),h%,w%)
292 PROCset("40",B%(17),h%,w%)
293 PROCset("41",B%(18),h%,w%)
294 ENDPROC
295 :
296 DEF PROCset(string$,RETURN value%,RETURN width%,RETURN height%)
297 SYS 46,&118,area%,string$ TO,,value%:SYS 46,&128,area%,string$ TO,,,width%,height%
298 ENDPROC
299 :
300 DEF PROCmenu
301 PROCscr_black
302 drone%=0
303 done1=0:done2=0:done3=0:done4=0
304 !scale%=1:scale%!4=1:scale%!8=1:scale%!12=1
305 end=FALSE
306 step=1
307 screen=1
308 REM SYS 6,112,screen:COLOUR135:CLS:SYS 6,113,screen
309 PROCcolours(3)
310 PROCdrawtitle
311 PROCdrawknights
312 PROCdrawkeys
313 PROCdrawboxes
314 SYS&2E,36+256,area%,"ptr_sword",1,0,0
315 VDU5
316 MOUSE ON:OFF:PROCscr_show
317 ENDPROC
318 :
319 DEF PROCdrawtitle
320 !scale%=6:scale%!4=2
321 scale%!8=2:scale%!12=2
322 SYS 46,&134,area%,"words",0,940,0,scale%
323 ENDPROC
324 :
325 DEF PROCdrawknights
326 !scale%=4:scale%!4=4:scale%!8=3
327 scale%!12=3:SYS 46,&134,area%,"red",900,450,0,scale%
328 SYS 46,&134,area%,"green",100,450,0,scale%
329 ENDPROC
330 :
331 DEF PROCdrawkeys
332 LOCAL c%,a$,x%:VDU5:PROCsize(16,8)
333 PROCshadow("Player 1",100,420,1,8)
334 PROCshadow("Player 2",900,420,1,8):PROCsize(8,8)
335 FOR c%=0 TO 4:a$=FNkeyname(1,c%)+" - "+act$(c%):x%=392-LEN(a$)*16:IF x%>164 THEN x%=164
336 PROCshadow(a$,x%,380-c%*32,10,4):PROCshadow(FNkeyname(2,c%)+" - "+act$(c%),900,380-c%*32,11,4):NEXT
337 PROCshadow("Delete - Pause",400,380,0,4)
338 PROCshadow("  Copy - Unpause",400,348,0,4)
339 PROCshadow("     Q - Quiet on/off",400,316,0,4)
340 PROCshadow("     Tab - Return to main menu",400-32,284,0,4)
341 GCOL12:RECTANGLE 540,392,200,56:PROCshadow("Keys",608,436,14,4):REM Opens the Keys screen, in place of the old KEYS heading
351 REM
352 PROCdrawcredits
354 VDU4
355 ENDPROC
356 :
357 DEF PROCdrawboxes
358 VDU5:GCOL 1:RECTANGLE400,480,480,400:GCOL11:RECTANGLE416,496,216,168:GCOL15:RECTANGLE FILL424,512,200,48:GCOL11:RECTANGLE416,580+116,216,168:GCOL15:RECTANGLE FILL424,712,200,48
359 GCOL11:RECTANGLE648,496,216,168:GCOL15:RECTANGLE FILL656,512,200,48:GCOL11:RECTANGLE648,580+116,216,168:GCOL15:RECTANGLE FILL656,712,200,48:PROCsize(32,8):PROCshadow(STR$(foodval),424,752,12,8):PROCshadow(STR$(weapval),424,552,12,8)
360 PROCshadow(STR$(televal),656,752,12,8):PROCshadow(STR$(shldval),656,552,12,8):PROCsize(8,8):PROCshadow("Select to increase, Adjust to decrease",336,920,0,4)
361 PROCshadow("Food",492,848,11,4):SYS46,&122,area%,"pro3b",500,782,8:PROCshadow("Weapons",468,648,11,4):SYS46,&122,area%,"wep0b",500,582,8:PROCshadow("Teleports",660+24,848,11,4):SYS46,&122,area%,"pro1b",736,782,8
362 PROCshadow("Shields",700,648,11,4):SYS 46,&122,area%,"pro0b",736,582,8:
363 PROCbutton(0,"Instructions",9):PROCbutton(2,"Host",14):PROCbutton(3,"Join",14):PROCbutton(4,"Desktop",14):PROCbutton(5,"Load cave",9)
364 GCOL11:RECTANGLE FILL218,124,196,56:PROCbutton(1,"Play",14)
365 PROCsize(32,8):VDU4
367 ENDPROC
368 :
369 DEF PROCdronening:REM Attaching a voice cuts off the channel's sound, so only attach it just before each groan
370 drone%=TIME:PROCscr_tick
371 IF done1=0:IF drone%>0:SYS "XOS_CLI","Channel. 2 ARG":SOUND2,-15,&100,100:done1=1
372 IF done2=0:IF drone%>480:SYS "XOS_CLI","Channel. 2 ARG":SOUND2,-15,&200,100:done2=1
373 IF done3=0:IF drone%>880:SYS "XOS_CLI","Channel. 2 ARG":SOUND2,-15,&300,100:done3=1
374 IF done4=0:IF drone%>1290:SYS "XOS_CLI","Channel. 2 ARG":SOUND2,-15,&200,100:done4=1
375 IF drone%>1730:drone%=0:TIME=0:done1=0:done2=0:done3=0:done4=0
376 ENDPROC
377 :
378 DEF PROCmouse
379 IF screen=1 AND INKEY-99:PROCstartgame(0,"",""):ENDPROC
380 LOCAL MX%,MY%,but%
381 PROCscr_mouse(MX%,MY%,but%)
382 IF but%=0 THEN ENDPROC
383 IF but%=4 step=1
384 IF but%=1 step=-1
385 CASE screen OF
386 WHEN 1:
387 food=FNrange(424,712,200,48):weap=FNrange(424,512,200,48)
388 tran=FNrange(656,712,200,48):shld=FNrange(656,512,200,48)
389 play=FNrange(216,120,200,64)
390 help=FNrange(0,120,200,64):host=FNrange(432,120,200,64):join=FNrange(648,120,200,64)
391 quit=FNrange(864,120,200,64):keys=FNrange(540,392,200,56):IF keys THEN PROCscr_fade:PROCkeys:ENDPROC
392 new=FNrange(1080,120,200,64)
393 IF food GCOL15:RECTANGLE FILL424,712,200,48:foodval+=step:PROCcheckvals:PROCshadow(STR$(foodval),424,752,12,8)
394 IF weap GCOL15:RECTANGLE FILL424,512,200,48:weapval+=step:PROCcheckvals:PROCshadow(STR$(weapval),424,552,12,8)
395 IF tran GCOL15:RECTANGLE FILL656,712,200,48:televal+=step:PROCcheckvals:PROCshadow(STR$(televal),656,752,12,8)
396 IF shld GCOL15:RECTANGLE FILL656,512,200,48:shldval+=step:PROCcheckvals:PROCshadow(STR$(shldval),656,552,12,8)
397 IF play OR host OR join PROCstartbutton:ENDPROC
398 IF help PROCscr_fade:PROCinstruct:PROCscr_fade:PROCclearbanks:PROCmenu:ENDPROC
399 IF new PROCscr_fade:PROCloadnewcaves:PROCscr_fade:PROCclearbanks:PROCmenu:ENDPROC
400 IF quit PROCscr_fade:PROCquit:ENDPROC
401 WHEN 2:
402 yes=FNrange(250,250,160,64)
403 no=FNrange(930,250,160,64)
404 IF yes THEN end=TRUE
405 IF no THEN PROCscr_fade:PROCclearbanks:PROCmenu:ENDPROC
406 WHEN 3:PROCkeysmouse
407 ENDCASE:ENDPROC
408 :
409 DEF PROCinstruct
410 LOCAL mx%,my%,mb%:VDU5,24,0;0;1279;940;:GCOL 135:CLG:VDU26:PROCsize(16,8)
411 PROCshadow("INSTRUCTIONS",28*16,908,12,8):PROCsize(8,8)
412 PROCshadow("You have knocked over the pint glass of Big Biceps McCrinkle, the strongest",40,850,9,4)
413 PROCshadow("warrior in the land. Insulted, he demands a duel to the death within the caverns",0,850-32,9,4)
414 PROCshadow("situated beneath the kingdom's mountain range.",17*16,850-64,9,4)
415 PROCshadow("Both players must find each other, picking up any suitable weapons and armour",24,850-128,9,4)
416 PROCshadow("before battling it out until one player's energy level reaches zero, and the",32,850-160,9,4)
417 PROCshadow("last one standing wins the duel.",24*16,850-192,9,4)
418 PROCshadow("Collecting food and red potion bottles increases your energy. Collecting shields",0,850-256,9,4):
419 PROCshadow("increases your resistance to your opponent's chosen weapon. Collecting green",32,(850-256)-32,9,4)
420 PROCshadow("potion bottles teleport you to random locations. Use the teleports to transport",8,(850-256)-64,9,4)
421 PROCshadow("you to predefined locations. Be aware of the fact that some walls are not solid!",0,(850-256)-96,9,4)
422 REM PROCshadow("solid!",37*16,(850-256)-128,9,4)
423 PROCshadow("The weapons you will come across can either be thrown, fired or held.",5.5*16,(850-256)-128,9,4)
424 PROCshadow("As a rule, held weapons are less effective than the others, particularly if",40,(850-256)-192,9,4)
425 PROCshadow("the opponent has an obviously more powerful weapon. But it is up to you to",48,(850-256)-224,9,4)
426 PROCshadow("find out which weapons are the best.",22*16,850-512,9,4)
427 PROCshadow("When you play, the screen is divided into two parts. The top half is for",64,(850-544)-32,9,4)
428 PROCshadow("player one, the bottom half for player two. For each half, there is a status",32,(850-544)-64,9,4)
429 PROCshadow("box, showing the currently held weapon, a magic map to show your opponent rough",8,(850-544)-96,9,4)
430 PROCshadow("location, the player's energy level and armour strength. You can carry a maximum",0,(850-544)-128,9,4)
431 PROCshadow("of five shields at any one time. Good Luck!",18.5*16,(850-544)-160,9,4):
432 GCOL 12:RECTANGLE 352,32,560,64:GCOL 11:RECTANGLE FILL 354,36,556,56
433 PROCshadow("Click mouse button to continue...",368,80,12,4)
434 PROCcolours(3)
435 REPEAT
436 PROCscr_mouse(mx%,my%,mb%)
437 PROCdronening
438 UNTIL mb%<>0
439 ENDPROC
440 :
441 DEF PROCquit
442 screen=2:VDU 5,24,0;0;1279;940;:GCOL135:CLG:VDU26
443 PROCdrawknights:PROCsize(16,8)
444 PROCshadow("Are you sure you want to return",9*16,400,14,8)
445 PROCshadow("to the desktop ?",24*16,400-40,14,8)
446 GCOL 12:RECTANGLE 250,250,160,64
447 PROCshadow("YES",250+32,250+48,12,8)
448 GCOL 11:RECTANGLE 930,250,160,64
449 PROCshadow("NO",930+48,250+48,11,8)
450 PROCcolours(3)
451 ENDPROC
452
453 DEF PROCloadnewcaves
454 LOCAL mx%,my%,mb%:VDU 5,24,0;0;1279;940;
455 GCOL 135
456 CLG
457 PROCdrawknights
458 PROCsize(16,8)
459 PROCshadow("Select a new set of caves to load",7*16,400,14,8)
460 PROCsize(8,8)
461 myownnumber%=0
462 datafiles%=FNreadfiles("CavenDuel:Screens",&022)
463 PROCcolours(3)
464 printx=250
465 printy=280
466 mapnum=1
467 loaded=0
468 REPEAT
469 GCOL11
470 RECTANGLE FILL printx,printy,192,40
471 VDU5
472 GCOL0
473 MOVEprintx+16,printy+32
474 PRINT fname$(mapnum)
475 printx+=212
476 mapnum+=1
477 IF printx>1025:printx=250:printy-=52
478 UNTIL mapnum>datafiles%
479 :
480 REPEAT
481 PROCscr_mouse(mx%,my%,mb%)
482 PROCdronening
483 x2=250
484 y2=280
485 FOR a=1TOdatafiles%
486 IF mx%>x2 AND mx%<x2+192 AND my%>y2 AND my%<y2+40 AND mb%=4:SOUND6,-15,190+(a*5),10:PROCloadnewscreens
487 x2+=212
488 IF x2>1025:x2=250:y2-=52
489 NEXT
490 UNTIL loaded=1
491 PROCscr_fade
492 ENDPROC
493 :
494 DEF PROCloadnewscreens
495 SYS&2E,36+256,area%,"ptr_wait",1,0,0
496 GCOL7
497 RECTANGLE FILL0,360,1280,50
498 VDU5
499 :
500 REM Clearing teleporters
501 PROCshadow("Clearing teleports",26*16,400,14,8):PROCscr_show
502 PROCclearteleports
510 :
511 GCOL7
512 RECTANGLE FILL0,360,1280,50
513 PROCshadow("Loading screens - "+fname$(a),26*16,400,14,8):PROCscr_show
514 PROCloadscreens("CavenDuel:Screens."+fname$(a))
515 loaded=1
516 SYS "XOS_CLI","Set Game$Path CavenDuel:Screens."+fname$(a)
517 ENDPROC
518 :
519 DEF FNreadfiles(dir$,filetype%)
520 LOCAL curfile%,file%,name$,name%,number%
521 curfile%=1:fname$()="":file%=0:REPEAT
522 SYS "OS_GBPB",10,dir$,block%,1,file%,63,"*" TO ,,,number%
523 name$="":name%=&14
524 WHILE block%?name%<>0
525 name$+=CHR$(block%?name%)
526 name%+=1
527 ENDWHILE
528 IF ((!block% >>> 8)AND &FFF)=filetype%:fname$(curfile%)=name$:curfile%+=1
529 file%+=1:myownnumber%+=1
530 UNTIL number%<>1
531 =curfile%-2
532 :
533 DEF PROCcheckvals
534 IF foodval>120 foodval=120
535 IF foodval<=5  foodval=5
536 IF weapval>30  weapval=30
537 IF weapval<=4  weapval=4
538 IF televal>10  televal=10
539 IF televal<=0  televal=0
540 IF shldval>20  shldval=20
541 IF shldval<=0  shldval=0
542 ENDPROC
543 :
544 DEF FNrange(RX,RY,RW,RH)
545 LOCAL XT,YT
546 XT=FALSE
547 IF MX%>RX AND MX%<(RX+RW):XT=TRUE
548 IF MY%>RY AND MY%<(RY+RH):YT=TRUE
549 IF (XT=FALSE) OR (YT=FALSE): =FALSE
550 MOVE RX,RY
551 PLOT &62,RW,RH:PROCscr_show
552 T%=TIME:REPEAT UNTIL TIME>T%+7
553 MOVE RX,RY
554 PLOT &62,RW,RH:PROCscr_show
555 =TRUE
556 :
557 DEF PROCsize(x%,y%):VDU 23,17,7,6,x%;y%|
558 ENDPROC
559 :
560 DEF PROCshadow(text$,x,y,col,gap)
561 VDU5
562 GCOL 7
563 MOVE x+gap,y-gap
564 PRINT text$
565 GCOL col
566 MOVE x,y
567 PRINT text$
568 VDU4
569 OFF
570 ENDPROC
571 :
572 DEF PROCtidy
573 PROCscr_fade
574 SYS "Hourglass_Off":PROCnet_close:IF quiet% THEN quiet%=FALSE:PROCquiet:REM Q's Quiet ends with the game
575 MOUSE OFF:VDU26:COLOUR128:CLS
576 SYS "OS_Byte",15,0
577 PROCscr_end
578 ENDPROC
579 :
580 DEF PROCplay
581 CLS:PROCscr_black:PROCclearbanks
582 MOUSE OFF
583 gapfire=0:PROCseed(FNnet_seed):REM A network game seeds both machines with the same number
584 REM Recall pre-positioned objects
585 FOR obj=1 TO numofobjs
586 IF numofobjs>0 THEN screen$(obj_scx(obj),obj_scy(obj),obj_x(obj),obj_y(obj))=obj_remem$(obj):REM FOR runs once even when there are none, which would blank the cave's first square
587 NEXT
588 PROCdrawgraphics
589 PROCplaceobjects
590 PROCsetupplayers
591 player%=1
592 PROCscreen(screenx(player%),screeny(player%),player%)
593 SOUND1,-15,&2000,100
594 player%=2
595 PROCscreen(screenx(player%),screeny(player%),player%)
596 SOUND1,-15,&1000,100
597 GCOL 63 TINT 192:LINE 0,508,1280,508
598 PROCgrab(1):PROCgrab(2)
599 player%=1:SYS 46,&122,area%,"1d0",YOUX(player%)*64,512+YOUY(player%)*32,8
600 player%=2:SYS 46,&122,area%,"2d0",YOUX(player%)*64,YOUY(player%)*32-4,8
601 PROCcolours(2)
602 frame%=TIME
603 REPEAT
604 SYS 46,&222,grab%,bg%,0,0,0
605 SYS 46,&222,grabtwo%,bg2%,0,512,0
606 PROCreadkeys:REM Every key is read here, once a frame; the game below only looks at pad%() and ctl%
607 IF energy(1)>0:IF keycheckrate=1:PROCkeys1
608 gapdo=0
609 weptype=0
610 IF weapon$(1)="wep1" OR weapon$(1)="wep4" THEN
611 gapdo=1
612 weptype=1
613 ELSE
614 weptype=2
615 PROCgap_fire
616 ENDIF
617 IF gapdo=0 THEN
618 PROCcheckweps
619 ELSE
620 IF weptype=1:IF pad%(1) AND 16:IF energy(1)>0:IF keycheckrate=1:PROCfire1
621 IF weptype=2:IF pad%(1) AND 16:IF energy(1)>0:IF gapdo=1:PROCfire1
622 PROCcheckweps
623 ENDIF
624 :
625 IF energy(2)>0:IF keycheckrate=1:PROCkeys2
626 IF pad%(2) AND 16:IF energy(2)>0:IF keycheckrate=1:PROCfire2
627 PROCcheckweps2
628 IF ctl% AND 1 THEN REPEAT UNTIL INKEY-106
629 IF ctl% AND 2 THEN quiet%=NOT quiet%:PROCquiet:REM Q switches Quiet on and off
631 IF ctl% AND 8:quitask%=TRUE:REM Asked once this frame is on the screen
632 player%=1:PROCprint:PROCprintbuls1
633 player%=2:PROCprint:PROCprintbuls1
634 PROCprintother
635 keycheckrate+=1:IF keycheckrate>1 THEN keycheckrate=0
636 IF hit1=1:hitcounter1=0:hit1=2
637 IF hit2=1:hitcounter2=0:hit2=2
638 IF hit1=2:hitcounter1+=1:PROCdrawblood_pl1
639 IF hit2=2:hitcounter2+=1:PROCdrawblood_pl2
640 IF hit1=2:IF hitcounter1>10:hit1=0:hitcounter1=0
641 IF hit2=2:IF hitcounter2>10:hit2=0:hitcounter2=0
642 PROCprintenergy
643 PROCprintmaps
644 IF energy(1)<=0 OR energy(2)<=0:counttillend%+=1:PROCprintwinner
645 IF counttillend%=1:SOUND2,-15,&1000,100:PROCfindwinner
646 frame%+=5:REPEAT UNTIL TIME-frame%>=0:IF TIME-frame%>20 THEN frame%=TIME:REM A frame starts every 5cs, however long this one took. After a short hold-up the game catches up; after a long one it carries on from now
647 PROCscr_frame
648 IF quitask% THEN quitask%=FALSE:IF FNsurequit THEN end%=1:SYS "XOS_CLI","CHANNEL. 2 ARG":SOUND2,-15,&100,100
651 UNTIL end%=1 OR counttillend%>90
652 TIME=0:creds=1:REM The menu's groans go by TIME
653 :
654 REM Clear map of waste.
655 scrposx=0:scrposy=0
656 REPEAT
657 FOR A=0TO15 :FOR B=0TO15:what$=screen$(scrposx,scrposy,A,B)
658 CASE what$ OF
659 WHEN "10","11","12","13","14","15","wep0","wep1","wep2","wep3","wep4":screen$(scrposx,scrposy,A,B)="0"
660 ENDCASE
661 NEXT:NEXT
662 scrposx+=1:IF scrposx>7 THEN scrposx=0:scrposy+=1
663 UNTIL scrposy>3
664 ENDPROC
665 :
666 DEF PROCgap_fire:gapdo=0
667 gapfire+=1
668 IF gapfire>3:gapfire=0:gapdo=1
669 ENDPROC
670 :
671 DEF PROCkeys1
672 player%=1
673 IF pad%(1) AND 1:YOUX(player%)-=1:move(player%)=0:dire$(player%)="l":buld1=3:PROCcheck:PROCcheckarea:anim(player%)=anim(player%)+1:PROCprint:PROCclear:ENDPROC
674 IF pad%(1) AND 2:YOUX(player%)+=1:move(player%)=1:dire$(player%)="r":buld1=1:PROCcheck:PROCcheckarea:anim(player%)=anim(player%)+1:PROCprint:PROCclear:ENDPROC
675 IF pad%(1) AND 4:YOUY(player%)+=1:move(player%)=2:dire$(player%)="u":buld1=0:PROCcheck:PROCcheckarea:anim(player%)=anim(player%)+1:PROCprint:PROCclear:ENDPROC
676 IF pad%(1) AND 8:YOUY(player%)-=1:move(player%)=3:dire$(player%)="d":buld1=2:PROCcheck:PROCcheckarea:anim(player%)=anim(player%)+1:PROCprint:PROCclear
677 ENDPROC
678 :
679 DEF PROCkeys2
680 player%=2
681 IF pad%(2) AND 1:YOUX(player%)-=1:move(player%)=0:dire$(player%)="l":buld2=3:PROCcheck:PROCcheckarea:anim(player%)+=1:PROCprint:ENDPROC
682 IF pad%(2) AND 2:YOUX(player%)+=1:move(player%)=1:dire$(player%)="r":buld2=1:PROCcheck:PROCcheckarea:anim(player%)+=1:PROCprint:ENDPROC
683 IF pad%(2) AND 4:YOUY(player%)+=1:move(player%)=2:dire$(player%)="u":buld2=0:PROCcheck:PROCcheckarea:anim(player%)+=1:PROCprint:ENDPROC
684 IF pad%(2) AND 8:YOUY(player%)-=1:move(player%)=3:dire$(player%)="d":buld2=2:PROCcheck:PROCcheckarea:anim(player%)+=1:PROCprint
685 ENDPROC
686 :
687 DEF PROCscreen(E,F,PLAY%)
688 C=0:D=994
689 IF PLAY%=2 THEN C=0:D=476
690 X=0:Y=15
691 REPEAT
692 a$=screen$(E,F,X,Y)
693 CASE a$ OF
694 WHEN "wep0":a%=20
695 WHEN "wep1":a%=21
696 WHEN "wep2":a%=22
697 WHEN "wep3":a%=23
698 WHEN "wep4":a%=24
699 WHEN "4":r%=FNrnd(2)-1:a%=17+r%
700 OTHERWISE:a%=VAL(a$)
701 ENDCASE
702 IF a%>19 AND a%<25 OR a%>5 AND a%<16 OR a%=19 THEN
703 SYS 46,&222,area%,B%(0),C,D,0:SYS 46,&222,area%,B%(a%),C,D,8
704 ELSE
705 SYS 46,&222,area%,B%(a%),C,D,0
706 ENDIF
707 X=X+1:C+=64:IF X>15 THEN Y=Y-1:X=0:C=0:D-=32
708 UNTIL Y<0
709 PROCgrab(PLAY%)
710 ENDPROC
711 :
712 DEF PROCremobject
713 IF numofobjs>200 THEN VDU7:ENDPROC
714 obj_remem$(numofobjs)=a$
715 obj_scx(numofobjs)=scrx:obj_scy(numofobjs)=scry
716 obj_x(numofobjs)=x:obj_y(numofobjs)=y
717 ENDPROC
718 :
719 DEF PROCcheck :b=0:dontdraw=0:offedge%=FNoffedge(player%):IF offedge% THEN ENDPROC
720 IF YOUX(player%)<0 :screenx(player%)-=1:YOUX(player%)=15:b=0:PROCcheckarea2:IF dontdraw=0 :PROCscreen(screenx(player%),screeny(player%),player%)
721 IF YOUX(player%)>15 :screenx(player%)+=1:YOUX(player%)=0:b=1:PROCcheckarea2:IF dontdraw=0 :PROCscreen(screenx(player%),screeny(player%),player%)
722 IF YOUY(player%)>15 :screeny(player%)+=1:YOUY(player%)=0:b=2:PROCcheckarea2:IF dontdraw=0 :PROCscreen(screenx(player%),screeny(player%),player%)
723 IF YOUY(player%)<0 :screeny(player%)-=1:YOUY(player%)=15:b=3:PROCcheckarea2:IF dontdraw=0 :PROCscreen(screenx(player%),screeny(player%),player%)
724 ENDPROC
725 :
726 DEF PROCcheckarea2
727 s$=screen$(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%))
728 IF b=0 :IF s$="1" OR s$="2" OR s$="3" OR s$="4" OR s$="19" THEN YOUX(player%)=0:screenx(player%)+=1:dontdraw=1
729 IF b=1 :IF s$="1" OR s$="2" OR s$="3" OR s$="4" OR s$="19" THEN YOUX(player%)=15:screenx(player%)-=1:dontdraw=1
730 IF b=2 :IF s$="1" OR s$="2" OR s$="3" OR s$="4" OR s$="19" THEN YOUY(player%)=15:screeny(player%)-=1:dontdraw=1
731 IF b=3 :IF s$="1" OR s$="2" OR s$="3" OR s$="4" OR s$="19" THEN YOUY(player%)=0:screeny(player%)+=1:dontdraw=1
732 ENDPROC
733 :
734 DEF PROCclear
735 f$=screen$(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%))
736 IF f$="wep0" OR f$="wep1" OR f$="wep2" OR  f$="wep3" OR  f$="wep4":ENDPROC
737 :
738 IF player%=1:SYS 46,&122,area%,screen$(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%)),YOUX(player%)*64,512+YOUY(player%)*32,8
739 IF player%=2:SYS 46,&122,area%,screen$(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%)),YOUX(player%)*64,(YOUY(player%)*32)-4,8
740 IF player%=1:IF screenx(2)=screenx(1) AND screeny(2)=screeny(1):SYS 46,256+34,area%,screen$(screenx(1),screeny(1),YOUX(1),YOUY(1)),YOUX(1)*64,(YOUY(1)*32)-4,8
741 IF player%=2:IF screenx(1)=screenx(2) AND screeny(1)=screeny(2):SYS 46,256+34,area%,screen$(screenx(2),screeny(2),YOUX(2),YOUY(2)),YOUX(2)*64,512+(YOUY(2)*32),8
742 ENDPROC
743 :
744 DEF PROCcheckarea:IF offedge% THEN ENDPROC:REM Stopped at the cave's edge, so the player hasn't moved
745 s$=screen$(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%))
746 IF move(player%)=0:PROCcheckforobjects:IF s$="1" OR s$="2" OR s$="3" OR s$="4" OR s$="19" THEN YOUX(player%)+=1:PROCcheck
747 IF move(player%)=1:PROCcheckforobjects:IF s$="1" OR s$="2" OR s$="3" OR s$="4" OR s$="19" THEN YOUX(player%)-=1:PROCcheck
748 IF move(player%)=2:PROCcheckforobjects:IF s$="1" OR s$="2" OR s$="3" OR s$="4" OR s$="19" THEN YOUY(player%)-=1:PROCcheck
749 IF move(player%)=3:PROCcheckforobjects:IF s$="1" OR s$="2" OR s$="3" OR s$="4" OR s$="19" THEN YOUY(player%)+=1:PROCcheck
750 ENDPROC
751 :
752 DEF PROCprint
753 IF anim(player%)>1:anim(player%)=0
754 name2$=STR$(player%)+dire$(player%)
755 IF player%=1 AND energy(1)>0:SYS 46,&122,area%,name2$+STR$(anim(player%)),YOUX(player%)*64,512+YOUY(player%)*32,8
756 IF player%=1 AND energy(1)<=0:SYS 46,&122,area%,"death",YOUX(player%)*64,512+YOUY(player%)*32,8
757 IF player%=2 AND energy(2)>0:SYS 46,&122,area%,name2$+STR$(anim(player%)),YOUX(player%)*64,(YOUY(player%)*32)-4,8
758 IF player%=2 AND energy(2)<=0:SYS 46,&122,area%,"death",YOUX(player%)*64,(YOUY(player%)*32)-4,8
759 ENDPROC
760 :
761 DEF PROCprintother
762 name2$="2"+dire$(2)
763 IF screenx(1)=screenx(2) AND screeny(1)=screeny(2) AND energy(2)>0:SYS 46,&122,area%,name2$+STR$(anim(2)),YOUX(2)*64,512+(YOUY(2)*32),8
764 IF screenx(1)=screenx(2) AND screeny(1)=screeny(2) AND energy(2)<=0:SYS 46,&122,area%,"death",YOUX(2)*64,512+(YOUY(2)*32),8
765 name2$="1"+dire$(1)
766 IF screenx(2)=screenx(1) AND screeny(2)=screeny(1) AND energy(1)>0:SYS 46,&122,area%,name2$+STR$(anim(1)),YOUX(1)*64,(YOUY(1)*32)-4,8
767 IF screenx(2)=screenx(1) AND screeny(2)=screeny(1) AND energy(1)<=0:SYS 46,&122,area%,"death",YOUX(1)*64,(YOUY(1)*32)-4,8
768 ENDPROC
769 :
770 DEF PROCcheckforobjects
771 CASE s$ OF
772 WHEN "10","11","12","13","14","15":PROCdeleteobject
773 WHEN "wep0","wep1","wep2","wep3","wep4":PROCsortwepchange
774 WHEN "6":PROCrandomteleport
775 WHEN "7":PROCteleport_to_set_position
776 ENDCASE
777 ENDPROC
778 :
779 DEF PROCdeleteobject
780 CASE s$ OF
781 WHEN "10" : PROCgetshield
782 WHEN "11" : PROCgetapple
783 WHEN "12" : PROCgetfish
784 WHEN "15" : PROCgettrans
785 WHEN "13" : PROCgetpotion
786 WHEN "14" : PROCgetsandwich
787 ENDCASE
788 ENDPROC
789 :
790 REM Part for collecting a shield.
791 DEF PROCgetshield
792 SYS "XOS_CLI","CHANNEL. 5 ObjGet"
793 IF shield(player%)<6:SOUND5,-15,&1000,100:shield(player%)+=1
794 IF shield(player%)<6:screen$(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%))="0"
795 IF shield(player%)<6:PROCclearblock(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%),player%)
796 IF shield(player%)<6:IF screenx(1)=screenx(2) AND screeny(1)=screeny(2):PROCcol2
797 IF shield(player%)<6 PROCgrab(player%)
798 IF shield(player%)>=6:SOUND5,-15,&200,100:shield(player%)-=1
799 PROCprint
800 ENDPROC
801 :
802 REM Part for collecting a teleporter.
803 DEF PROCgettrans
804 SYS "XOS_CLI","CHANNEL. 5 Rotate"
805 SOUND5,-15,&1000,100
806 screen$(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%))="0"
807 PROCclearblock(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%),player%)
808 IF screenx(1)=screenx(2) AND screeny(1)=screeny(2):PROCcol2
809 PROCgrab(player%)
810 PROCprint
811 PROCrandomteleport
812 ENDPROC
813 :
814 REM Part for collecting a potion bottle.
815 DEF PROCgetpotion
816 SYS "XOS_CLI","CHANNEL. 5 Rotate"
817 SOUND5,-15,&2000,100
818 screen$(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%))="0"
819 PROCclearblock(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%),player%)
820 IF screenx(1)=screenx(2) AND screeny(1)=screeny(2):PROCcol2
821 PROCgrab(player%)
822 PROCprint
823 energy(player%)+=8
824 ENDPROC
825 :
826 REM Part for collecting a sandwich.
827 DEF PROCgetsandwich
828 SYS "XOS_CLI","CHANNEL. 5 ObjGet"
829 SOUND5,-15,&2000,100
830 screen$(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%))="0"
831 PROCclearblock(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%),player%)
832 IF screenx(1)=screenx(2) AND screeny(1)=screeny(2):PROCcol2
833 PROCgrab(player%)
834 PROCprint
835 energy(player%)+=4
836 ENDPROC
837 :
838 REM Part for collecting a fish.
839 DEF PROCgetfish
840 SYS "XOS_CLI","CHANNEL. 5 ObjGet"
841 SOUND5,-15,&4000,10
842 screen$(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%))="0"
843 PROCclearblock(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%),player%)
844 IF screenx(1)=screenx(2) AND screeny(1)=screeny(2):PROCcol2
845 PROCgrab(player%)
846 PROCprint
847 energy(player%)+=6
848 ENDPROC
849 :
850 REM Part for collecting an apple.
851 DEF PROCgetapple
852 SYS "XOS_CLI","CHANNEL. 5 ObjGet"
853 SOUND5,-15,&3000,10
854 screen$(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%))="0"
855 PROCclearblock(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%),player%)
856 IF screenx(1)=screenx(2) AND screeny(1)=screeny(2):PROCcol2
857 PROCgrab(player%)
858 PROCprint
859 energy(player%)+=4
860 ENDPROC
861 :
862 DEF PROCcol2
863 IF player%=1:PROCclearblock(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%),2):PROCgrab(2)
864 IF player%=2:PROCclearblock(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%),1):PROCgrab(1)
865 ENDPROC
866 :
867 DEF PROCrandomteleport
868 SYS "XOS_CLI","CHANNEL. 4 Hit"
869 SOUND4,-15,&1000,100
870 :
871 REPEAT
872 R1%=FNrnd(8)-1:R2%=FNrnd(4)-1:R3%=FNrnd(15):R4%=FNrnd(15)
873 UNTIL screen$(R1%,R2%,R3%,R4%)="0" OR screen$(R1%,R2%,R3%,R4%)="5":screenx(player%)=R1%:screeny(player%)=R2%:YOUX(player%)=R3%:YOUY(player%)=R4%
874 PROCscreen(screenx(player%),screeny(player%),player%):PROCgrab(player%)
875 ENDPROC
876 :
877 DEF PROCteleport_to_set_position
878 FOR tele%=0TOtelenum%
879 IF tscx(tele%)=screenx(player%) AND tscy(tele%)=screeny(player%) AND tx(tele%)=YOUX(player%) AND ty(tele%)=YOUY(player%):PROCshift_to_position
880 NEXT
881 ENDPROC
882 :
883 DEF PROCshift_to_position
884 SYS "XOS_CLI","CHANNEL. 4 Hit":SOUND4,-15,&1000,100
885 REM Remove 'REM' commands here if you want a failure rate on teleporters
886 REM Z%=RND(3)-1
887 REM IF Z%=1:PROCrandomteleport:ENDPROC
888 screenx(player%)=teletoscx(tele%):screeny(player%)=teletoscy(tele%)
889 YOUX(player%)=teletox(tele%):YOUY(player%)=teletoy(tele%)
890 PROCscreen(screenx(player%),screeny(player%),player%):PROCgrab(player%)
891 ENDPROC
892 :
893 DEF PROCfire1
894 IF weapon$(1)="0" THEN ENDPROC
895 IF fire1>10:fire1=0
896 IF activbul(fire1)=1 THEN
897 fire1+=1
898 ELSE
899 activbul(fire1)=1
900 fire1x(fire1)=YOUX(1):fire1y(fire1)=YOUY(1)
901 fire1scx(fire1)=screenx(1):fire1scy(fire1)=screeny(1)
902 fire1dir(fire1)=buld1:fire1range(fire1)=-1:firefr1(fire1)=0
903 REM fire1+=1:IF fire1>10 THEN fire1=0
904 SYS "XOS_CLI","CHANNEL. 7 Fire"
905 IF weapon$(1)="wep4":SOUND7,-15,&200,100
906 IF weapon$(1)="wep3":SOUND7,-15,&1000,100
907 IF weapon$(1)="wep2":SOUND7,-15,&500,100
908 IF weapon$(1)="wep1":SOUND7,-10,&1500,100
909 IF weapon$(1)="wep0":SOUND7,-15,&1000,100
910 ENDIF
911 ENDPROC
912 :
913 DEF PROCfire2
914 IF weapon$(2)="0":ENDPROC
915 IF fire2>10:fire2=0
916 IF activdos(fire2)=1 THEN
917 fire2+=1
918 ELSE
919 activdos(fire2)=1
920 fire2x(fire2)=YOUX(2):fire2y(fire2)=YOUY(2)
921 fire2scx(fire2)=screenx(2):fire2scy(fire2)=screeny(2)
922 fire2dir(fire2)=buld2:fire2range(fire2)=0:firefr2(fire2)=0
923 SYS "XOS_CLI","CHANNEL. 8 Fire"
924 IF weapon$(2)="wep4":SOUND8,-15,&200,100
925 IF weapon$(2)="wep3":SOUND8,-15,&1000,100
926 IF weapon$(2)="wep2":SOUND8,-15,&500,100
927 IF weapon$(2)="wep1":SOUND8,-10,&200,100
928 IF weapon$(2)="wep0":SOUND8,-15,&1000,10
929 ENDIF
930 ENDPROC
931 :
932 DEF PROCcheckweps
933   bollets2%=0
934   REPEAT
935     IF activbul(bollets2%)<>0 THEN
936       IF fire1dir(bollets2%)=0:fire1y(bollets2%)+=1
937       IF fire1dir(bollets2%)=2:fire1y(bollets2%)-=1
938       IF fire1dir(bollets2%)=1:fire1x(bollets2%)+=1
939       IF fire1dir(bollets2%)=3:fire1x(bollets2%)-=1
940       IF fire1x(bollets2%)<0:fire1scx(bollets2%)-=1:fire1x(bollets2%)=15
941       IF fire1x(bollets2%)>15:fire1scx(bollets2%)+=1:fire1x(bollets2%)=0
942       IF fire1y(bollets2%)<0:fire1scy(bollets2%)-=1:fire1y(bollets2%)=15
943       IF fire1y(bollets2%)>15:fire1scy(bollets2%)+=1:fire1y(bollets2%)=0
944       PROCcheckblock(fire1scx(bollets2%),fire1scy(bollets2%),fire1x(bollets2%),fire1y(bollets2%))
945       IF feedback$="1" OR feedback$="2" OR feedback$="3" OR feedback$="4" OR feedback$="6" OR feedback$="7" :activbul(bollets2%)=0:SYS "XOS_CLI","CHANNEL. 5 Sides":SOUND5,-15,&2000,100
946       fire1range(bollets2%)+=1:PROCcheckrange
947     ENDIF
948     bollets2%+=1
949   UNTIL bollets2%>10
950   ENDPROC
951   :
952   DEF PROCcheckweps2
953     bullets%=0
954     REPEAT
955     IF activdos(bullets%)<>0 THEN
956       IF fire2dir(bullets%)=0:fire2y(bullets%)+=1
957       IF fire2dir(bullets%)=2:fire2y(bullets%)-=1
958       IF fire2dir(bullets%)=1:fire2x(bullets%)+=1
959       IF fire2dir(bullets%)=3:fire2x(bullets%)-=1
960       IF fire2x(bullets%)<0:fire2scx(bullets%)-=1:fire2x(bullets%)=15
961       IF fire2x(bullets%)>15:fire2scx(bullets%)+=1:fire2x(bullets%)=0
962       IF fire2y(bullets%)<0:fire2scy(bullets%)-=1:fire2y(bullets%)=15
963       IF fire2y(bullets%)>15:fire2scy(bullets%)+=1:fire2y(bullets%)=0
964       PROCcheckblock(fire2scx(bullets%),fire2scy(bullets%),fire2x(bullets%),fire2y(bullets%))
965       IF feedback$="1" OR feedback$="2" OR feedback$="3" OR feedback$="4" OR feedback$="6" OR feedback$="7" :activdos(bullets%)=0:SYS "XOS_CLI","CHANNEL. 6 Sides":SOUND6,-15,&2000,100
966       fire2range(bullets%)+=1:PROCcheckrange2
967     ENDIF
968     bullets%+=1
969   UNTIL bullets%>10
970   ENDPROC
971 :
972 DEF PROCcheckrange
973 IF weapon$(1)="wep0":IF fire1range(bollets2%)=16:fire1range(bollets2%)=0:PROCresetfire2(1)
974 IF weapon$(1)="wep1":IF fire1range(bollets2%)=1:fire1range(bollets2%)=-1:PROCresetfire2(1)
975 IF weapon$(1)="wep2":IF fire1range(bollets2%)=48:fire1range(bollets2%)=0:PROCresetfire2(1)
976 IF weapon$(1)="wep3":IF fire1range(bollets2%)=10:fire1range(bollets2%)=0:PROCresetfire2(1)
977 IF weapon$(1)="wep4":IF fire1range(bollets2%)=1:fire1range(bollets2%)=-1:PROCresetfire2(1)
978 ENDPROC
979 DEF PROCcheckrange2
980 IF weapon$(2)="wep0":IF fire2range(bullets%)=16:fire2range(bullets%)=0:PROCresetfire2(2)
981 IF weapon$(2)="wep1":IF fire2range(bullets%)=2:fire2range(bullets%)=0:PROCresetfire2(2)
982 IF weapon$(2)="wep2":IF fire2range(bullets%)=48:fire2range(bullets%)=0:PROCresetfire2(2)
983 IF weapon$(2)="wep3":IF fire2range(bullets%)=10:fire2range(bullets%)=0:PROCresetfire2(2)
984 IF weapon$(2)="wep4":IF fire2range(bullets%)=2:fire2range(bullets%)=0:PROCresetfire2(2)
985 ENDPROC
986 :
987 DEF PROCclearblock(scx,scy,z,x,pl%)
988 CASE screen$(scx,scy,z,x) OF
989 WHEN "wep0","wep1","wep2","wep3","wep4","6","7","8":PROCsort_out_other_blocks:ENDPROC
990 ENDCASE
991 :
992 IF pl%=1:SYS 46,&222,area%,B%(0),z*64,512+x*32,0:SYS 46,&122,area%,screen$(scx,scy,z,x),z*64,512+x*32,8
993 IF pl%=2:SYS 46,&222,area%,B%(0),z*64,x*32-4,0:SYS 46,&122,area%,screen$(scx,scy,z,x),z*64,x*32-4,8
994 ENDPROC
995 :
996 DEF PROCsort_out_other_blocks
997 IF pl%=1:SYS 46,&222,area%,B%(0),z*64,512+x*32,0
998 IF pl%=1:SYS 46,&122,area%,screen$(scx,scy,z,x),z*64,512+x*32,8
999 IF pl%=2:SYS 46,&222,area%,B%(0),z*64,x*32-4,0
1000 IF pl%=2:SYS 46,&122,area%,screen$(scx,scy,z,x),z*64,x*32-4,8
1001 ENDPROC
1002 :
1003 DEF PROCcheckblock(scx,scy,z,x)
1004 IF scx<0 OR scx>7 OR scy<0 OR scy>3 THEN feedback$="1" ELSE feedback$=screen$(scx,scy,z,x):REM Off the cave's edge, a shot stops as if it hit a wall
1005 ENDPROC
1006 :
1007 DEF PROCprintbuls1
1008 CASE player% OF
1009 WHEN 1:IF weapon$(1)<>"0":PROCprintbuls1_1
1010 WHEN 2:IF weapon$(2)<>"0":PROCprintbuls1_2
1011 ENDCASE
1012 ENDPROC
1013 :
1014 DEF PROCprintbuls1_1
1015   bolls%=0
1016   REPEAT
1017     IF activbul(bolls%)<>0 THEN
1018       firefr1(bolls%)+=1
1019       IF firefr1(bolls%)>3:firefr1(bolls%)=0
1020       IF screenx(1)=fire1scx(bolls%) AND screeny(1)=fire1scy(bolls%) THEN
1021         IF weapon$(1)="wep0" THEN
1022           SYS 46,&122,area%,weapon$(1)+STR$(firefr1(bolls%)),fire1x(bolls%)*64,512+fire1y(bolls%)*32,8
1023         ELSE
1024           SYS 46,&122,area%,weapon$(1)+STR$(fire1dir(bolls%)),fire1x(bolls%)*64,512+fire1y(bolls%)*32,8
1025         ENDIF
1026       ENDIF
1027       IF YOUX(2)=fire1x(bolls%) AND YOUY(2)=fire1y(bolls%) AND screenx(2)=fire1scx(bolls%) AND screeny(2)=fire1scy(bolls%):PROChitplayer1
1028       IF screenx(2)=fire1scx(bolls%) AND screeny(2)=fire1scy(bolls%):PROCprintotherbuls
1029     ENDIF
1030     bolls%+=1
1031   UNTIL bolls%=11
1032 ENDPROC
1033 :
1034 DEF PROCprintotherbuls
1035   IF weapon$(1)="wep0" THEN
1036     SYS 46,&122,area%,weapon$(1)+STR$(firefr1(bolls%)),fire1x(bolls%)*64,fire1y(bolls%)*32-4,8
1037   ELSE
1038     SYS 46,&122,area%,weapon$(1)+STR$(fire1dir(bolls%)),fire1x(bolls%)*64,fire1y(bolls%)*32-4,8
1039   ENDIF
1040 ENDPROC
1041 :
1042 DEF PROCprintbuls1_2
1043   bolls%=0
1044   REPEAT
1045     IF activdos(bolls%)<>0 THEN
1046       firefr2(bolls%)+=1
1047       IF firefr2(bolls%)>3:firefr2(bolls%)=0
1048       IF screenx(2)=fire2scx(bolls%) AND screeny(2)=fire2scy(bolls%) THEN
1049         IF weapon$(2)="wep0" THEN
1050           SYS 46,&122,area%,weapon$(2)+STR$(firefr2(bolls%)),fire2x(bolls%)*64,fire2y(bolls%)*32-4,8
1051         ELSE
1052           SYS 46,&122,area%,weapon$(2)+STR$(fire2dir(bolls%)),fire2x(bolls%)*64,fire2y(bolls%)*32-4,8
1053         ENDIF
1054       ENDIF
1055       IF fire2x(bolls%)=YOUX(1) AND fire2y(bolls%)=YOUY(1) AND fire2scx(bolls%)=screenx(1) AND fire2scy(bolls%)=screeny(1):PROChitplayer2
1056       IF screenx(1)=fire2scx(bolls%) AND screeny(1)=fire2scy(bolls%):PROCprintotherbuls2
1057     ENDIF
1058     bolls%+=1
1059   UNTIL bolls%=11
1060 ENDPROC
1061 :
1062 DEF PROCprintotherbuls2
1063   IF weapon$(2)="wep0" THEN
1064     SYS 46,&122,area%,weapon$(2)+STR$(firefr2(bolls%)),fire2x(bolls%)*64,512+fire2y(bolls%)*32,8
1065   ELSE
1066     SYS 46,&122,area%,weapon$(2)+STR$(fire2dir(bolls%)),fire2x(bolls%)*64,512+fire2y(bolls%)*32,8
1067   ENDIF
1068 ENDPROC
1069 :
1070 REM Grab Screen
1071 DEF PROCgrab(pl%)
1072 IF pl%=1:PROCscr_grab(grabtwo%,gg$,512,1023):SYS46,&118,grabtwo%,gg$ TO,,bg2%
1073 IF pl%=2:PROCscr_grab(grab%,g$,0,508):SYS46,&118,grab%,g$ TO,,bg%
1074 ENDPROC
1075 :
1076 DEF PROCsortwepchange
1077 copy$=screen$(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%))
1078 backup$=copy$:screen$(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%))=weapon$(player%):weapon$(player%)=backup$
1079 SYS "XOS_CLI","CHANNEL. 4 Hit"
1080 SOUND4,-15,&400,100
1081 PROCclearblock(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%),player%)
1082 IF screenx(1)=screenx(2) AND screeny(1)=screeny(2):PROCsort2
1083 PROCgrab(player%):PROCprint
1084 ENDPROC
1085 :
1086 DEF PROCsort2
1087 IF player%=1:PROCclearblock(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%),2):PROCgrab(2)
1088 IF player%=2 THEN PROCclearblock(screenx(player%),screeny(player%),YOUX(player%),YOUY(player%),1):PROCgrab(1)
1089 ENDPROC
1090 :
1091 DEF PROCresetbul(p%)
1092 CASE p% OF
1093 WHEN 1:
1094 fire1scy(bolls%)=0:fire1scx(bolls%)=0
1095 fire1y(bolls%)=0:fire1x(bolls%)=0
1096 activbul(bolls%)=0
1097 WHEN 2:
1098 fire2scy(bolls%)=0:fire2scx(bolls%)=0
1099 fire2y(bolls%)=0:fire2x(bolls%)=0
1100 activdos(bolls%)=0
1101 ENDCASE
1102 ENDPROC
1103 :
1104 DEF PROCresetfire2(p%)
1105 CASE p% OF
1106 WHEN 1:
1107 fire1scy(bollets2%)=0:fire1scx(bollets2%)=0
1108 fire1y(bollets2%)=0:fire1x(bollets2%)=0
1109 activbul(bollets2%)=0:fire1range(bollets2%)=0
1110 WHEN 2:
1111 fire2scy(bullets%)=0:fire2scx(bullets%)=0
1112 fire2y(bullets%)=0:fire2x(bullets%)=0
1113 activdos(bullets%)=0:fire2range(bullets%)=0
1114 ENDCASE
1115 ENDPROC
1116 :
1117 DEF PROCprintenergy
1118 GCOL5
1119 IF energy(1)>0 AND energy(1)<184:RECTANGLE FILL1050,560,50,energy(1)
1120 IF energy(2)>0 AND energy(2)<184:RECTANGLE FILL1050,48,50,energy(2)
1121 IF energy(2)>=184:GCOL5:RECTANGLE FILL1050,48,50,184:GCOL7:LINE1075,48,1075,48+184:LINE1050,48+92,1075,48+184:LINE1100,48+92,1075,48+184
1122 IF energy(1)>=184:GCOL5:RECTANGLE FILL1050,560,50,184:GCOL7:LINE1075,560,1075,560+184:LINE1050,560+92,1075,560+184:LINE1100,560+92,1075,560+184
1123 :
1124 IF shield(2)=5:GCOL 11:RECTANGLE FILL1200,52,50,184
1125 IF shield(1)=5:GCOL 11:RECTANGLE FILL1200,564,50,184
1126 :
1127 IF shield(2)>0 THEN PROCprint_shields_2
1128 IF shield(1)>0 THEN PROCprint_shields_1
1129 IF weapon$(1)="0" THEN : ELSE SYS46,&122,area%,weapon$(1),1122,866,8
1130 IF weapon$(2)="0" THEN : ELSE SYS46,&122,area%,weapon$(2),1122,346,8
1131 ENDPROC
1132 :
1133 DEF PROCprintmaps
1134   REM use screenx(player%),screeny(player%) to determine position
1135   GCOL7:RECTANGLE FILL 1112,260,80,40
1136   RECTANGLE FILL 1112,780,80,40
1137   GCOL10:RECTANGLE FILL (1112+(screenx(1)*10)),(260+(screeny(1)*12)),10,5
1138   GCOL9:RECTANGLE FILL (1112+(screenx(2)*10)),(780+(screeny(2)*12)),10,5
1139 ENDPROC
1140 :
1141 DEF PROCprint_shields_2
1142 Y=0
1143 IF shield(2)<6 THEN
1144 FOR A%=1TOshield(2)
1145 SYS 46,&122,area%,"10",1192,56+Y,8
1146 Y+=36
1147 NEXT
1148 ENDIF
1149 ENDPROC
1150 :
1151 DEF PROCprint_shields_1
1152 Y=0
1153 IF shield(1)<6 THEN
1154 FOR A%=1TOshield(1)
1155 SYS 46,&122,area%,"10",1192,568+Y,8
1156 Y+=36
1157 NEXT
1158 ENDIF
1159 ENDPROC
1160 :
1161 DEF PROChitplayer1
1162 IF energy(2)>0 THEN
1163 IF energy(2)>0 AND shield(2)>0:SYS "XOS_CLI","CHANNEL. 6 Sides":SOUND6,-15,&4000,100
1164 IF energy(2)>0 AND shield(2)=0:SYS "XOS_CLI","CHANNEL. 2 ARG":SOUND2,-15,&3000,1
1165 ENDIF
1166 PROCresetbul(1)
1167 IF shield(2)<>0 THEN
1168 CASE weapon$(1) OF
1169 WHEN"wep0":reduce_shield(2)+=3
1170 WHEN"wep1":reduce_shield(2)+=2
1171 WHEN"wep2":reduce_shield(2)+=1
1172 WHEN"wep3":reduce_shield(2)+=0.5
1173 WHEN"wep4":reduce_shield(2)+=3
1174 ENDCASE
1175 IF reduce_shield(2)>5:reduce_shield(2)=0:shield(2)-=1
1176 ENDPROC
1177 ELSE
1178 IF weapon$(1)="wep0":energy(2)-=16
1179 IF weapon$(1)="wep1":energy(2)-=12
1180 IF weapon$(1)="wep2":energy(2)-=8
1181 IF weapon$(1)="wep3":energy(2)-=4
1182 IF weapon$(1)="wep4":energy(2)-=16
1183 hit2=1
1184 ENDIF
1185 ENDPROC
1186 :
1187 DEF PROChitplayer2
1188 IF energy(1)>0 THEN
1189 IF energy(1)>0 AND shield(1)>0:SYS "XOS_CLI","CHANNEL. 5 Sides":SOUND5,-15,&4000,100
1190 IF energy(1)>0 AND shield(1)=0:SYS "XOS_CLI","CHANNEL. 3 ARG":SOUND3,-15,&2000,1
1191 ENDIF
1192 PROCresetbul(2)
1193 IF shield(1)<>0 THEN
1194 CASE weapon$(2) OF
1195 WHEN"wep0":reduce_shield(1)+=3
1196 WHEN"wep1":reduce_shield(1)+=2
1197 WHEN"wep2":reduce_shield(1)+=1
1198 WHEN"wep3":reduce_shield(1)+=0.5
1199 WHEN"wep4":reduce_shield(1)+=3
1200 ENDCASE
1201 IF reduce_shield(1)>5:reduce_shield(1)=0:shield(1)-=1
1202 ENDPROC
1203 ELSE
1204 IF weapon$(2)="wep0":energy(1)-=16
1205 IF weapon$(2)="wep1":energy(1)-=12
1206 IF weapon$(2)="wep2":energy(1)-=8
1207 IF weapon$(2)="wep3":energy(1)-=4
1208 IF weapon$(2)="wep4":energy(1)-=16
1209 hit1=1
1210 ENDIF
1211 ENDPROC
1212 :
1213 DEF PROCdrawblood_pl1
1214 SYS46,&122,area%,"gore"+STR$(FNrnd(2)-1),YOUX(1)*64,512+YOUY(1)*32,8
1215 IF screenx(1)=screenx(2) AND screeny(1)=screeny(2):SYS46,&122,area%,"gore"+STR$(FNrnd(2)-1),YOUX(1)*64,YOUY(1)*32-4,8
1216 ENDPROC
1217 :
1218 DEF PROCdrawblood_pl2
1219 SYS46,&122,area%,"gore"+STR$(FNrnd(2)-1),YOUX(2)*64,YOUY(2)*32-4,8
1220 IF energy(2)>0 AND shield(2)=0 AND screenx(2)=screenx(1) AND screeny(2)=screeny(1):SYS46,&122,area%,"gore"+STR$(FNrnd(2)-1),YOUX(2)*64,512+YOUY(2)*32,8
1221 ENDPROC
1222 :
1223 DEF PROCfindwinner
1224 IF energy(1)<=0 AND energy(2)>0:playertwowin=TRUE
1225 IF energy(2)<=0 AND energy(1)>0:playeronewin=TRUE
1226 IF energy(1)<=0 AND energy(2)<=0:playerdraw=TRUE
1227 ENDPROC
1228 :
1229 DEF PROCprintwinner
1230 IF playeronewin OR playertwowin:speed-=2.2
1231 IF playerdraw:speed-=1.6
1232 IF speed<0:speed=0
1233 c+=speed
1234 IF playeronewin:PROCprintonewin(c)
1235 IF playertwowin:PROCprinttwowin(c)
1236 IF playerdraw:PROCprintdraw(c)
1237 IF ctl% AND 16:counttillend%=90
1238 ENDPROC
1239 :
1240 DEF PROCprintonewin(x)
1241 SYS46,&122,area%,"announce",x+80,210,8
1242 SYS46,&122,area%,"announce",x+80,710,8
1243 SYS46,&122,area%,"player1",x+320,706,8
1244 SYS46,&122,area%,"player2",x+314,206,8
1245 SYS46,&122,area%,"winner",x+600,710,8
1246 SYS46,&122,area%,"loser",x+600,210,8
1247 ENDPROC
1248 :
1249 DEF PROCprinttwowin(x)
1250 SYS46,&122,area%,"announce",x+80,210,8
1251 SYS46,&122,area%,"announce",x+80,710,8
1252 SYS46,&122,area%,"player1",x+320,706,8
1253 SYS46,&122,area%,"player2",x+314,206,8
1254 SYS46,&122,area%,"loser",x+600,710,8
1255 SYS46,&122,area%,"winner",x+600,210,8
1256 ENDPROC
1257 :
1258 DEF PROCprintdraw(x)
1259 SYS46,&122,area%,"draw!",x,210,8
1260 SYS46,256+34,area%,"draw!",x,710,8
1261 ENDPROC
1262 :
1263 DEF PROCdrawgraphics
1264 SYS46,&122,area%,"statforplay1",1030,516,8
1265 SYS46,&122,area%,"statforplay2",1030,0,8
1266 SYS46,&122,area%,"health",1058,12,8
1267 SYS46,&122,area%,"health",1058,524,8
1268 SYS46,&122,area%,"shield",1192,8,8
1269 SYS46,&122,area%,"shield",1192,524,8
1270 GCOL7
1271 RECTANGLE FILL1200,52,50,184
1272 RECTANGLE FILL1200,564,50,184
1273 RECTANGLE FILL1118,862,68,36
1274 RECTANGLE FILL1118,342,68,36
1275 RECTANGLE FILL1050,48,50,184
1276 RECTANGLE FILL1050,560,50,184
1277 GCOL0
1278 RECTANGLE1200,52,48,184
1279 RECTANGLE1202,52,48,184
1280 RECTANGLE1200,564,48,184
1281 RECTANGLE1202,564,48,184
1282 RECTANGLE1118,862,68,36
1283 RECTANGLE1118,342,68,36
1284 ENDPROC
1285 :
1286 DEF PROCsetupplayers
1287 screenx(1)=remem1sx
1288 screeny(1)=remem1sy
1289 screenx(2)=rememdossx
1290 screeny(2)=rememdossy
1291 YOUX(1)=remem1x
1292 YOUX(2)=rememdosx
1293 YOUY(1)=remem1y
1294 YOUY(2)=rememdosy
1295 xpos=0:ypos=0:anim()=0:energy()=50:shield()=0:weapon$()="0"
1296 fire1range()=0:fire2range()=0:firefr1()=0:firefr2()=0
1297 fire1=0:fire2=0:buld1=2:buld2=2
1298 dire$()="d":player%=1:keycheckrate=0:no1%=0:no2%=0
1299 checkdone%=0:noprint%=0:pause%=0:end%=0:counttillend%=0:quitask%=FALSE
1300 playeronewin=FALSE:playertwowin=FALSE:playerdraw=FALSE
1301 speed=60:c=-800
1302 hit1=0:hit2=0
1303 hitcounter1=0:hitcounter2=0
1304 ENDPROC
1305 :
1306 DEF PROCload_screens
1307 ab%=0:cd%=0
1308 REPEAT
1309 PROCloadscreen(ab%,cd%)
1310 ab%+=1:IF ab%>7:cd%+=1:ab%=0
1311 UNTIL cd%>3
1312 ENDPROC
1313 :
1314 REM Place game objects on map
1315 DEF PROCplaceobjects
1316 FOR abcd%=1 TO foodval
1317 REPEAT
1318 R1%=FNrnd(8)-1:R2%=FNrnd(4)-1:R3%=FNrnd(15):R4%=FNrnd(15):obj$=STR$(FNrnd(4)-1+11)
1319 UNTIL screen$(R1%,R2%,R3%,R4%)="0"
1320 screen$(R1%,R2%,R3%,R4%)=obj$
1321 NEXT
1322 :
1323 REM Place shields on map
1324 FOR abcd%=1 TO shldval
1325 REPEAT
1326 R1%=FNrnd(8)-1:R2%=FNrnd(4)-1:R3%=FNrnd(15):R4%=FNrnd(15):obj$="10"
1327 UNTIL screen$(R1%,R2%,R3%,R4%)="0"
1328 screen$(R1%,R2%,R3%,R4%)=obj$
1329 NEXT
1330 :
1331 REM Place teleporter potions on map.
1332 FOR abcd%=1 TO televal
1333 REPEAT
1334 R1%=FNrnd(8)-1:R2%=FNrnd(4)-1:R3%=FNrnd(15):R4%=FNrnd(15)
1335 UNTIL screen$(R1%,R2%,R3%,R4%)="0"
1336 screen$(R1%,R2%,R3%,R4%)="15"
1337 NEXT
1338 :
1339 REM Place weapons on map
1340 FOR abcde%=1 TO weapval
1341 REPEAT
1342 R1%=FNrnd(8)-1:R2%=FNrnd(4)-1:R3%=FNrnd(15):R4%=FNrnd(15):obj$="wep"+STR$(FNrnd(5)-1)
1343 UNTIL screen$(R1%,R2%,R3%,R4%)="0"
1344 screen$(R1%,R2%,R3%,R4%)=obj$
1345 NEXT
1346 ENDPROC
1347 :
1348 DEF PROCclearbanks
1349 PROCscr_clear(135)
1357 ENDPROC
1358 :
1359 DEF PROCclearbanks2
1360 PROCscr_clear(128)
1368 ENDPROC
1369 :
1370 DEF PROCreadkeys:REM Pads: 1 left, 2 right, 4 up, 8 down, 16 fire, from each player's keys in kin%() and kin2%(). ctl%: 1 pause, 2 Quiet (as Q goes down), 8 quit, 16 skip winner
1371 LOCAL p%,c%,b%,k%:FOR p%=1 TO 2:b%=0:FOR c%=0 TO 4:k%=kin%(p%,c%):IF INKEY(k%) THEN b%+=1<<c% ELSE k%=kin2%(p%,c%):IF k% THEN IF INKEY(k%) THEN b%+=1<<c%
1372 NEXT:pad%(p%)=b%:NEXT:k%=INKEY-17:qdown%=k% AND NOT qheld%:qheld%=k%:REM A second key of 0 means none: INKEY(0) would take a key from the buffer
1373 ctl%=-(INKEY-90)-2*qdown%-8*(INKEY-97)-16*(INKEY-99):quitby%=0:REM In a network game, the player who pressed Tab
1374 IF FNnet_player THEN PROCnetkeys
1375 ENDPROC
1376 :
1377 DEF PROCnetkeys:REM This machine plays one side, on either set of keys; the other machine sends the other side's
1378 LOCAL me%,them%,p%
1379 p%=FNnet_player
1380 me%=pad%(1) OR pad%(2) OR (ctl% AND 24)<<2
1381 PROCnet_swap(me%,FNstatecheck,them%)
1382 pad%(p%)=me% AND 31:pad%(3-p%)=them% AND 31:IF p%=1 THEN quitby%=2+((me% AND 32)<>0) ELSE quitby%=2+((them% AND 32)<>0)
1383 ctl%=(ctl% AND 6) OR ((me% OR them%)>>2 AND 24):REM Sound stays on this machine; Delete's pause is off, as it would stop the other player too (Tab's question pauses both machines, in step)
1384 IF FNnet_lost THEN ctl%=ctl% OR 8
1385 ENDPROC
1386 :
1387 DEF FNstatecheck:REM 1 to 128 from the game's state, which both machines in a network game must agree on every frame
1388 =(((rnd% AND 255)+YOUX(1)+3*YOUY(1)+5*YOUX(2)+7*YOUY(2)+11*screenx(1)+13*screeny(1)+17*screenx(2)+19*screeny(2)+23*INT(energy(1))+29*INT(energy(2))) AND 127)+1
1389 :
1390 DEF PROCseed(s%):REM The game's own random numbers: the same seed always gives the same game, unlike RND
1391 rnd%=s%:IF rnd%=0 THEN rnd%=1
1392 ENDPROC
1393 :
1394 DEF FNrnd(n%):REM 1 to n%, like RND(n%), from a xorshift generator
1395 rnd%=rnd% EOR (rnd%<<13)
1396 rnd%=rnd% EOR (rnd%>>>17)
1397 rnd%=rnd% EOR (rnd%<<5)
1398 =(rnd%>>>1) MOD n%+1
1399 :
1400 DEF PROCstartbutton:REM Play, Host or Join on the menu has been clicked
1401 IF play PROCstartgame(0,"",""):ENDPROC
1402 IF host PROChost:ENDPROC
1403 PROCjoin
1404 ENDPROC
1405 :
1406 DEF PROCstartgame(role%,address$,room$):REM Connect first if this is a network game, then play. room$ is for the internet relay, as FNnet_connect
1407 LOCAL x%,y%,b%
1408 IF FNnet_connect(role%,address$,room$,TIME) AND role%<>0 THEN PROCsharecave
1409 IF FNnet_lost THEN
1410 IF FNnet_why="Cancelled" THEN PROCclearstatus ELSE PROCuser_netstatus(FNnet_why)
1411 PROCnet_close
1412 REPEAT:PROCscr_tick:PROCscr_mouse(x%,y%,b%):UNTIL b%=0 AND INKEY-99=0
1413 ENDPROC
1414 ENDIF
1415 PROCscr_fade:PROCclearbanks2:PROCplay:PROCscr_fade:PROCclearbanks:PROCmenu
1416 IF FNnet_lost THEN PROCuser_netstatus(FNnet_why)
1417 PROCnet_close
1418 ENDPROC
1419 :
1420 DEF PROCjoin:REM Ask for the host's address or room code, and remember it for next time
1421 LOCAL a$,c$
1422 a$=FNaskaddress
1423 IF a$="" THEN PROCclearstatus:ENDPROC
1424 SYS "XOS_CLI","Set CavernDuel$Address "+a$
1425 c$=FNroomcode(a$):IF c$<>"" THEN PROCstartgame(2,FNserver,c$) ELSE PROCstartgame(2,a$,"")
1426 ENDPROC
1427 :
1428 DEF FNaskaddress:REM Type an address or room code in the strip along the bottom of the menu; "" if cancelled
1429 LOCAL a$,k%,x%,y%,b%
1430 a$=FNnet_var("CavernDuel$Address")
1431 REPEAT:PROCscr_tick:PROCscr_mouse(x%,y%,b%):UNTIL b%=0
1432 SYS "OS_Byte",15,0
1433 REPEAT
1434 PROCuser_netstatus("Host's address or room code: "+a$+"_  (Tab cancels)")
1435 REPEAT:PROCdronening:k%=INKEY(10):UNTIL k%>=0
1436 CASE k% OF
1437 WHEN 8,127:a$=LEFT$(a$,LEN(a$)-1)
1438 WHEN 9:=""
1439 OTHERWISE:IF LEN(a$)<30 AND FNaddrchar(k%) THEN a$+=CHR$k%
1440 ENDCASE
1441 UNTIL k%=13 AND a$<>""
1442 =a$
1443 :
1444 DEF PROCsharecave:REM The host sends its settings and cave. Both machines then load the cave afresh, so nothing is left over from an earlier game
1445 LOCAL n%,t%,e%,f%
1446 PROCuser_netstatus("Sharing the cave")
1447 IF FNnet_player=1 THEN
1448 SYS "OS_File",5,"<Game$Path>" TO t%,,,,n%
1449 IF t%<>1 OR n%>cavesize% THEN PROCnet_stop("This cave file can't be sent"):ENDPROC
1450 SYS "OS_File",255,"<Game$Path>",cave%+20,0
1451 !cave%=n%:cave%!4=foodval:cave%!8=weapval:cave%!12=televal:cave%!16=shldval
1452 PROCnet_send(cave%,20+n%)
1453 ELSE
1454 PROCnet_recv(cave%,20):IF FNnet_lost THEN ENDPROC
1455 n%=!cave%:IF n%<0 OR n%>cavesize% THEN PROCnet_stop("The host's cave file is too big"):ENDPROC
1456 PROCnet_recv(cave%+20,n%):IF NOT FNnet_lost THEN IF NOT FNsharedok(n%) THEN PROCnet_stop("The host's settings or cave aren't valid")
1457 IF FNnet_lost THEN ENDPROC ELSE foodval=cave%!4:weapval=cave%!8:televal=cave%!12:shldval=cave%!16
1458 SYS "XOS_File",10,"<Wimp$ScrapDir>.CDuelCave",&022,,cave%+20,cave%+20+n% TO e%;f%
1459 IF f% AND 1 THEN PROCnet_stop("Can't save the host's cave (is !Scrap missing?)"):ENDPROC
1460 SYS "XOS_CLI","Set Game$Path <Wimp$ScrapDir>.CDuelCave"
1461 ENDIF
1462 IF FNnet_lost THEN ENDPROC
1463 PROCuser_netstatus("Loading the cave")
1464 PROCclearteleports:PROCloadscreens("<Game$Path>")
1465 PROCshowside:PROCnet_begin
1466 ENDPROC
1467 :
1468 DEF PROCclearteleports
1469 teletoscx()=0:teletoscy()=0:teletox()=0:teletoy()=0
1470 tscx()=0:tscy()=0:tx()=0:ty()=0
1471 ENDPROC
1472 :
1473 DEF PROCbutton(i%,text$,col%):REM One of the buttons along the bottom of the menu
1474 GCOL12:RECTANGLE216*i%,120,200,64:PROCshadow(text$,216*i%+100-LEN(text$)*8,168,col%,4)
1475 ENDPROC
1476 :
1477 DEF PROCdrawcredits
1478 PROCshadow("© Graeme & Stephen Scott 1994-2026",(23*16),80,9,4)
1479 PROCshadow("Visit www.sassquad.net for the latest updates",(17.5*16),32,9,4)
1480 ENDPROC
1481 :
1482 DEF PROCclearstatus:REM Back to the credits in the strip along the bottom of the menu
1483 GCOL7:RECTANGLE FILL0,0,1280,112:PROCsize(8,8):PROCdrawcredits:PROCsize(32,8):PROCscr_show
1484 ENDPROC
1485 :
1486 DEF PROCuser_netstatus(text$):REM Network messages go in a strip along the bottom of the menu
1487 text$=LEFT$(text$,79):GCOL7:RECTANGLE FILL0,0,1280,112:PROCsize(8,8):PROCshadow(text$,640-LEN(text$)*8,72,0,0):PROCsize(32,8):PROCscr_show:REM Back to the size the menu draws its numbers in
1488 ENDPROC
1489 :
1490 DEF PROCshowside:REM A moment to see which player this machine plays, before the first frame
1491 LOCAL t%
1492 IF FNnet_player=1 THEN PROCuser_netstatus("You are Player 1 - green, top half of the screen") ELSE PROCuser_netstatus("You are Player 2 - red, bottom half of the screen")
1493 t%=TIME:REPEAT:UNTIL TIME-t%>300
1494 ENDPROC
1495 :
1496 DEF FNsharedok(n%):REM Is what the host sent usable? It may be from someone we don't know, so check it against the menu's limits and the cave format
1497 IF cave%!4<5 OR cave%!4>120 OR cave%!8<4 OR cave%!8>30 OR cave%!12<0 OR cave%!12>10 OR cave%!16<0 OR cave%!16>20 THEN =FALSE
1498 =FNcaveok(cave%+20,n%)
1499 :
1500 DEF FNcaveok(p%,n%):REM A cave file: one byte, then 32 screens, each 256 squares and a "-". A staircase (7) is followed by four letters giving its destination, A being 0
1501 LOCAL i%,s%,c%,k%,tele%,obj%,p1%,p2%
1502 i%=1
1503 FOR s%=1 TO 32
1504 FOR c%=1 TO 256
1505 IF i%>=n% THEN =FALSE
1506 k%=p%?i%:i%+=1
1507 IF (k%<48 OR k%>57) AND (k%<65 OR k%>72) AND k%<>80 AND k%<>81 THEN =FALSE
1508 IF k%=80 THEN p1%+=1
1509 IF k%=81 THEN p2%+=1
1510 IF k%>=65 AND k%<=70 THEN obj%+=1
1511 IF k%=55 THEN
1512 IF i%+4>n% THEN =FALSE
1513 IF p%?i%<65 OR p%?i%>72 OR p%?(i%+1)<65 OR p%?(i%+1)>68 OR p%?(i%+2)<65 OR p%?(i%+2)>80 OR p%?(i%+3)<65 OR p%?(i%+3)>80 THEN =FALSE
1514 i%+=4:tele%+=1
1515 ENDIF
1516 NEXT
1517 IF i%>=n% THEN =FALSE
1518 IF p%?i%<>45 THEN =FALSE
1519 i%+=1
1520 NEXT
1521 =i%=n% AND tele%<=20 AND obj%<=200 AND p1%=1 AND p2%=1
1522 :
1523 DEF PROChost:REM Host on the home network, or through the internet relay, which gives a room code to pass on
1524 CASE FNaskwhere OF
1525 WHEN "H":PROCstartgame(1,FNnet_var("CavernDuel$Relay"),"")
1526 WHEN "I":PROCstartgame(1,FNserver,"+")
1527 OTHERWISE:PROCclearstatus
1528 ENDCASE
1529 ENDPROC
1530 :
1531 DEF FNaskwhere:REM "H" for the home network, "I" for the internet, "" if cancelled
1532 LOCAL k%,x%,y%,b%
1533 REPEAT:PROCscr_tick:PROCscr_mouse(x%,y%,b%):UNTIL b%=0
1534 SYS "OS_Byte",15,0
1535 PROCuser_netstatus("Host on your home network (H) or the internet (I)?  (Tab cancels)")
1536 REPEAT:PROCdronening:k%=INKEY(10) OR 32:UNTIL k%=104 OR k%=105 OR k%=41:REM h, i or Tab, either case
1537 IF k%=41 THEN =""
1538 =CHR$(k%-32)
1539 :
1540 DEF FNserver:REM Where the internet relay is: CavernDuel$Server, if set, for testing
1541 LOCAL s$
1542 s$=FNnet_var("CavernDuel$Server"):IF s$="" THEN s$="relay.sassquad.net"
1543 =s$
1544 :
1545 DEF FNroomcode(a$):REM a$ in capitals if it's a room code (four letters), otherwise ""
1546 LOCAL i%,k%,c$
1547 IF LEN(a$)<>4 THEN =""
1548 FOR i%=1 TO 4
1549 k%=ASC(MID$(a$,i%,1)) AND &DF:IF k%<65 OR k%>90 THEN =""
1550 c$+=CHR$k%
1551 NEXT
1552 =c$
1553 :
1554 DEF FNaddrchar(k%):REM Can k% be part of an address, a name or a room code?
1555 =(k%>=48 AND k%<=58) OR k%=45 OR k%=46 OR (k%>=65 AND k%<=90) OR (k%>=97 AND k%<=122)
1556 :
1557 DEF FNoffedge(p%):REM Has player p% just stepped off the edge of the cave? A cave needn't have walls all round, so the edge stops them as a wall would
1558 IF YOUX(p%)<0 AND screenx(p%)=0 THEN YOUX(p%)=0:=TRUE
1559 IF YOUX(p%)>15 AND screenx(p%)=7 THEN YOUX(p%)=15:=TRUE
1560 IF YOUY(p%)<0 AND screeny(p%)=0 THEN YOUY(p%)=0:=TRUE
1561 IF YOUY(p%)>15 AND screeny(p%)=3 THEN YOUY(p%)=15:=TRUE
1562 =FALSE
1563 :
1564 DEF FNsurequit:REM Tab during a game: ask before leaving it, as the game can't be gone back to. In a network game both machines pause, in step, while the player who pressed Tab decides
1565 IF counttillend%>0 OR FNnet_lost THEN =TRUE
1566 LOCAL k%,held%,mine%,ans%,p%
1567 p%=FNnet_player
1568 IF p%=0 OR p%=quitby% THEN PROCquitbox("Return to the menu?","Y - Yes      N - No") ELSE PROCquitbox("Game paused","Player "+STR$quitby%+" is deciding whether to leave")
1569 PROCscr_frame
1570 REPEAT
1571 frame%+=5:REPEAT UNTIL TIME-frame%>=0:IF TIME-frame%>20 THEN frame%=TIME
1572 k%=-(INKEY-69)-2*(INKEY-86):REM 1 while Y is down, 2 while N is
1573 IF k% THEN held%=k% ELSE IF held% THEN mine%=held%:REM An answer counts once its key is let go, so N doesn't also move player 2
1574 IF p%=0 THEN ans%=mine% ELSE PROCquitswap
1575 PROCscr_tick
1576 UNTIL ans%
1577 SYS "OS_Byte",15,0
1578 =ans%=1
1579 :
1580 DEF PROCquitswap:REM One frame of a network game's pause: the player who asked sends their answer, 128 for no or 129 for yes, and both machines act on it in the same frame
1581 LOCAL m%,t%
1582 IF p%=quitby% AND mine%<>0 THEN m%=128-(mine%=1)
1583 PROCnet_swap(m%,FNstatecheck,t%)
1584 IF FNnet_lost THEN ans%=1:ENDPROC
1585 IF p%<>quitby% THEN m%=t%
1586 IF m% AND 128 THEN ans%=2-(m% AND 1)
1587 ENDPROC
1588 :
1589 DEF PROCquitbox(a$,b$):REM The question, or what the other player sees meanwhile, in the middle of the cave
1590 GCOL7:RECTANGLE FILL 192,432,640,160:GCOL15:RECTANGLE 192,432,640,160
1591 PROCsize(16,8):PROCshadow(a$,512-LEN(a$)*16,568,5,4)
1592 PROCsize(8,8):PROCshadow(b$,512-LEN(b$)*8,496,0,4)
1593 ENDPROC
1594 :
1595 DEF PROCkeysinit:REM Each player's five keys, as INKEY's negative numbers: kin%(player,control), and kin2%() a second key or 0
1596 LOCAL k%,n$:DIM kin%(2,4),kin2%(2,4),okin%(2,4),okin2%(2,4),act$(4),kname$(127):act$()="Left","Right","Up","Down","Fire"
1597 qheld%=FALSE:qdown%=FALSE:keysaved%=FALSE
1598 RESTORE +2:REPEAT:READ k%,n$:IF k%>=0 THEN kname$(k%)=n$
1599 UNTIL k%<0:PROCstandardkeys:PROCloadkeys:ENDPROC
1600 DATA 3,L Shift,4,L Ctrl,5,L Alt,6,R Shift,7,R Ctrl,8,R Alt,16,Q,17,3,18,4,19,5,20,F4,21,8,22,F7,23,-,24,6,25,Left arrow,26,Keypad 6,27,Keypad 7,28,F11,29,F12,30,F10,31,Scroll Lk
1601 DATA 33,W,34,E,35,T,36,7,37,I,38,9,39,0,41,Down arrow,42,Keypad 8,43,Keypad 9,45,`,47,Backspace,48,1,49,2,50,D,51,R,53,U,54,O,55,P,56,[,57,Up arrow,58,Keypad +,59,Keypad -,60,Kp Enter
1602 DATA 61,Insert,62,Home,63,Page Up,64,Caps Lock,65,A,66,X,67,F,68,Y,69,J,70,K,72,;,73,Return,74,Keypad /,76,Keypad .,77,Num Lock,78,Page Down,79,'
1603 DATA 81,S,82,C,83,G,84,H,85,N,86,L,88,],89,Delete,91,Keypad *,93,=,94,\,96,Tab,97,Z,98,Space,99,V,100,B,101,M,102,",",103,.,104,/,105,Copy
1604 DATA 106,Keypad 0,107,Keypad 1,108,Keypad 3,112,Escape,113,F1,114,F2,115,F3,116,F5,117,F6,118,F8,119,F9,121,Right arrow,122,Keypad 4,123,Keypad 5,124,Keypad 2,-1,end
1605 REM Internal key numbers, as OS_Byte 121 gives them, checked by pressing each key in RPCEmu
1606 :
1607 DEF PROCstandardkeys:REM Z X F C G, and B N K M L with the keypad's 1 2 6 3 +
1608 kin%()=0,0,0,0,0,-98,-67,-68,-83,-84,-101,-86,-71,-102,-87
1609 kin2%()=0,0,0,0,0,0,0,0,0,0,-108,-125,-27,-109,-59
1610 ENDPROC
1611 :
1612 DEF FNkeysfile:REM In Choices where there is one, otherwise in the game's own folder
1613 IF FNnet_var("Choices$Write")="" THEN ="<CavenDuel$Dir>.Keys" ELSE ="<Choices$Write>.CavernDuel.Keys"
1614 :
1615 DEF PROCloadkeys:REM A line saying what the file is, then each control's key and second key (-1 for none), as internal key numbers
1616 LOCAL f%,l$,p%,c%,a%,b%,ok%:LOCAL ERROR:REM LOCAL ERROR goes after the other LOCALs
1617 ON ERROR LOCAL PROCkeysclose(f%):PROCstandardkeys:ENDPROC
1618 f%=OPENIN(FNkeysfile):IF f%=0 THEN ENDPROC
1619 ok%=GET$#f%="Cavern Duel keys 1"
1620 FOR p%=1 TO 2:FOR c%=0 TO 4:l$=GET$#f%:a%=VAL(l$):b%=VAL(MID$(l$,INSTR(l$,",")+1))
1621 IF NOT FNkeyok(a%) OR (b%<>-1 AND NOT FNkeyok(b%)) THEN ok%=FALSE
1622 kin%(p%,c%)=-a%-1:kin2%(p%,c%)=(-b%-1) AND (b%<>-1):NEXT:NEXT
1623 CLOSE#f%:IF NOT ok% THEN PROCstandardkeys
1624 ENDPROC
1625 :
1626 DEF PROCsavekeys:REM keysaved% says whether it worked: the disc may be full or read-only
1627 LOCAL f%,p%,c%:LOCAL ERROR
1628 keysaved%=FALSE:ON ERROR LOCAL PROCkeysclose(f%):ENDPROC
1629 IF FNnet_var("Choices$Write")<>"" THEN SYS "XOS_CLI","CDir <Choices$Write>.CavernDuel"
1630 f%=OPENOUT(FNkeysfile):BPUT#f%,"Cavern Duel keys 1"
1631 FOR p%=1 TO 2:FOR c%=0 TO 4:BPUT#f%,STR$(-kin%(p%,c%)-1)+","+STR$(-kin2%(p%,c%)-1):NEXT:NEXT
1632 CLOSE#f%:f%=0:SYS "XOS_File",18,FNkeysfile,&FFF:keysaved%=TRUE
1633 ENDPROC
1634 :
1635 DEF PROCkeysclose(f%):IF f% THEN CLOSE#f%
1636 ENDPROC
1637 :
1638 DEF FNkeyok(k%)=k%>=3 AND k%<=127 AND (k%<9 OR k%>11) AND NOT FNreserved(k%)
1639 :
1640 DEF FNreserved(k%)=k%=16 OR k%=29 OR k%=89 OR k%=96 OR k%=105 OR k%=112:REM Q, F12, Delete, Tab, Copy and Escape do other jobs
1641 :
1642 DEF FNkeyname(p%,c%):LOCAL n$:n$=FNkname(-kin%(p%,c%)-1):IF kin2%(p%,c%) THEN n$+="/"+FNkname(-kin2%(p%,c%)-1)
1643 =n$
1644 :
1645 DEF FNkname(k%):IF k%<0 THEN ="?"
1646 IF kname$(k%)="" THEN ="Key "+STR$k%
1647 =kname$(k%)
1648 :
1649 DEF FNscankey:REM The lowest-numbered key held down, or 255 for none. Shift, Ctrl and Alt count as left or right; the mouse buttons (9 to 11) don't count
1650 LOCAL k%:SYS "OS_Byte",121,3 TO ,k%:IF k%>=9 AND k%<=11 THEN SYS "OS_Byte",121,12 TO ,k%
1651 =k%
1652 :
1653 DEF PROCkeys:REM The Keys screen: both players' keys, with buttons to change them
1654 screen=3:VDU 5,24,0;0;1279;940;:GCOL135:CLG:VDU26
1655 PROCdrawknights:PROCsize(16,8):PROCshadow("Choose your keys",384,900,14,8):PROCsize(8,8)
1656 PROCkeytable(0,0):PROCkeybutton(160,"Change keys"):PROCkeybutton(520,"Standard keys"):PROCkeybutton(880,"Back to menu")
1657 PROCkeymessage("Change keys asks each player to press their five keys in turn",0)
1658 PROCcolours(3)
1659 ENDPROC
1660 :
1661 DEF PROCkeybutton(x%,t$):GCOL12:RECTANGLE x%,200,240,64:PROCshadow(t$,x%+120-LEN(t$)*8,248,14,4)
1662 ENDPROC
1663 :
1664 DEF PROCkeytable(p%,c%):REM Both players' keys, with a box round player p%'s key for control c% if p% isn't 0
1665 LOCAL i%,y%,a$:GCOL7:RECTANGLE FILL 312,440,584,400:REM Between the knights, below the title
1666 PROCshadow("Player 1",392,820,10,4):PROCshadow("Player 2",680,820,11,4)
1667 FOR i%=0 TO 4:y%=760-i%*56:a$=FNkeyname(1,i%):PROCshadow(a$,520-LEN(a$)*16,y%,10,4)
1668 PROCshadow(act$(i%),600-LEN(act$(i%))*8,y%,0,4):PROCshadow(FNkeyname(2,i%),680,y%,11,4):NEXT
1669 IF p% THEN y%=760-c%*56:GCOL14:RECTANGLE 328-(p%=2)*344,y%-40,200,48:REM Player 1's names end at 520, player 2's start at 680
1670 PROCscr_show
1671 ENDPROC
1672 :
1673 DEF PROCkeymessage(t$,col%):GCOL7:RECTANGLE FILL 0,300,1280,80:PROCshadow(t$,640-LEN(t$)*8,360,col%,4):PROCscr_show
1674 ENDPROC
1675 :
1676 DEF PROCkeysmouse:REM A click on the Keys screen
1677 LOCAL ch%,st%,bk%:ch%=FNrange(160,200,240,64):st%=FNrange(520,200,240,64):bk%=FNrange(880,200,240,64)
1678 IF ch% THEN PROCchangekeys
1679 IF st% THEN PROCstandardkeys:PROCsavekeys:PROCkeytable(0,0):PROCkeymessage("Back to the standard keys"+FNsavednote,0)
1680 IF bk% THEN PROCscr_fade:PROCclearbanks:PROCmenu
1681 ENDPROC
1682 :
1683 DEF FNsavednote:IF keysaved% THEN =""
1684 =". They couldn't be saved, so they last until you leave"
1685 :
1686 DEF PROCchangekeys:REM Each player presses their five keys in turn. Tab puts them back as they were
1687 LOCAL p%,c%,k%,m$,ok%:okin%()=kin%():okin2%()=kin2%():kin%()=0:kin2%()=0
1688 FOR p%=1 TO 2:FOR c%=0 TO 4:PROCkeytable(p%,c%):PROCkeymessage("Player "+STR$p%+", press your key for "+act$(c%)+" (Tab cancels)",9+p%)
1689 PROCkeysreleased:ok%=FALSE
1690 REPEAT:PROCdronening:k%=FNscankey:m$="":IF k%<>255 AND k%<>96 THEN m$=FNkeyproblem(k%):ok%=(m$="")
1691 IF k%=96 THEN kin%()=okin%():kin2%()=okin2%():PROCkeytable(0,0):PROCkeymessage("Cancelled, so the keys are as they were",0):PROCkeysreleased:ENDPROC
1692 IF m$<>"" THEN PROCkeymessage(m$,11):PROCkeysreleased
1693 UNTIL ok%:kin%(p%,c%)=-k%-1:NEXT:NEXT
1694 PROCkeysreleased:PROCsavekeys:PROCkeytable(0,0):PROCkeymessage("Keys chosen"+FNsavednote,0)
1695 ENDPROC
1696 :
1697 DEF FNkeyproblem(k%):REM Why a key can't be used, or "" if it can
1698 IF FNreserved(k%) THEN ="Tab, Delete, Copy, Q, Escape and F12 are kept for the game"
1699 IF FNkeyused(k%) THEN ="That key is already used"
1700 =""
1701 :
1702 DEF FNkeyused(k%):LOCAL p%,c%,u%:FOR p%=1 TO 2:FOR c%=0 TO 4:IF kin%(p%,c%)=-k%-1 OR kin2%(p%,c%)=-k%-1 THEN u%=TRUE
1703 NEXT:NEXT:=u%
1704 :
1705 DEF PROCkeysreleased:REM Waits for every key to be let go, so one press isn't taken twice
1706 REPEAT:PROCdronening:UNTIL FNscankey=255
1707 ENDPROC
1708 :
1709 DEF PROCquiet:REM Turns the sound system off (Sound_Enable 1) or on (2). *Speaker Off left RISC OS 5 playing
1710 LOCAL c%:IF quiet% THEN SYS "XSound_Enable",1:ENDPROC
1711 FOR c%=1 TO 8:SOUND &10+c%,0,0,1:NEXT:REM Each channel is still holding the sound it had when Quiet began, which would play now: flush it with a silent note first
1712 SYS "XSound_Enable",2
1713 ENDPROC
