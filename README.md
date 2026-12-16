# FlatCAM — Tomi Bp Edition

A FlatCAM BETA 8.994 közösségi továbbfejlesztett változata PCB-tervezéshez és CNC-marási munkák előkészítéséhez.

Ez a repository a FlatCAM 8.994 forráskódját tartalmazza Tomi Bp által készített munkafolyamat- és kezelőfelületi fejlesztésekkel. Az eredeti FlatCAM-projektből indul ki, annak architektúráját és függőségeit megtartva.

A Tomi Bp Edition legfontosabb saját fejlesztése az NCC Tool-to-tool overlap kezelése, amely a többszerszámos rézeltávolításnál átfedést biztosít az egymást követő szerszámok megmunkálási területei között. Ez segít megszüntetni a szerszámhatárokon visszamaradó vékony rézcsíkokat és sorját, javítja a felület folytonosságát, és csökkentheti az utólagos tisztításból vagy ismételt marásból eredő felesleges gépidőt.

## 🇭🇺 Magyar bemutató

### A projektről

A Tomi Bp Edition a FlatCAM BETA 8.994 közösségi módosításokkal továbbfejlesztett változata. Célja a NYÁK (PCB) gyártásához kapcsolódó CNC-munkafolyamatok hatékonyabbá és megbízhatóbbá tétele. A projekt központi fejlesztése az NCC (Non-Copper Clearing – rézmentes területek kimarása) többszerszámos Tool-to-tool overlap funkciója. Emellett kezelőfelületi fejlesztéseket és EAGLE Excellon koordinátakorrekciót is tartalmaz.

Ez egy független, nem hivatalos közösségi kiadás.

## Saját fejlesztések

### 1. NCC Tool-to-tool overlap – a kiadás fő fejlesztése

A többszerszámos NCC megmunkálás egyik kritikus pontja a szerszámváltások közötti átmenet. Ha a kisebb szerszám csak pontosan addig dolgozik, ameddig az előző, nagyobb szerszám által kimart terület véget ér, a határon vékony, megmaradt rézcsík vagy sorja maradhat. A Tomi Bp Edition ezt a problémát kezeli a Tool-to-tool overlap funkcióval.

- A kisebb, következő szerszám a beállított mértékben ráfed az előző, nagyobb szerszám által már megtisztított területre.
- Az átfedés a szerszám szélességének százalékában állítható.
- Ezzel csökkenthető a szerszámhatárokon visszamaradó réz, a sorjaképződés és az utólagos kézi tisztítás szükségessége.
- A folyamatosabb átmenet megbízhatóbb, egyenletesebb rézeltávolítást tesz lehetővé.
- A jól beállított többszerszámos munkamenet csökkentheti a hibásan tisztított részek miatti ismételt marást és a felesleges gépidőt.
- Minden szerszámátmérőhöz külön Tool-to-tool overlap érték menthető.
- Az alapértelmezett kezdeti átfedési érték 60%.
- A mentés külön **Save tool-to-tool overlap** gombbal történik; a profilok átmérő szerint, egymástól függetlenül tárolódnak.

Ez a projekt elsődleges funkcionális fejlesztése: nem egyszerű kezelőfelületi kényelmi módosítás, hanem a többszerszámos NCC megmunkálás minőségét és hatékonyságát célzó változtatás.

### 2. Generate Geometry with All Tools

Az NCC eszköz új **Generate Geometry with All Tools** műveletet kapott.

- Az eredeti **Generate Geometry** funkció továbbra is a kijelölt szerszámokkal dolgozik.
- Az új művelet az összes felvett szerszámmal indítja a geometria generálását, a kijelöléstől függetlenül.
- A megoldás a meglévő NCC generáló rutint használja, nem egy külön geometriai algoritmust.

### 3. NCC Board perimeter – NYÁK külső kontúrja

- Az NCC felületen külön **Board perimeter** opció kapcsolható.
- Bekapcsolásakor a program a rézeltávolítást ténylegesen végző legnagyobb NCC szerszámhoz hozzáadja a külső kontúr marópályáját.
- A jelenlegi megvalósítás a kiválasztott NCC referencia-geometria konvex burkából (convex hull) indul ki, majd a kontúrt a szerszám sugarával kifelé tolja el.

### 4. EAGLE 10× Excellon koordinátakorrekció

- Az Excellon objektumon külön **EAGLE 10x coordinate correction** opció található.
- A korrekció a fúró- és horonykoordinátákra 0,1-es skálázást alkalmaz.
- A szerszámátmérőket nem módosítja.
- A jelölőnégyzet az aktuális forrásban alapértelmezetten be van kapcsolva.
- A funkció mellett monokróm EAGLE ikon jelenik meg.

### 5. NCC kezelőfelületi finomítások

Az NCC felület elrendezése és vezérlőelemei több ponton módosultak, többek között a külön overlap-mentés és a Board perimeter opció elhelyezése érdekében.

### 6. Set Origin by Coordinates – nullpont megadása pontos koordinátákkal

A korábbi, kizárólag a rajzfelületen történő kattintással használható nullpont-megadás mellett új, közvetlen koordinátabeviteli lehetőség került a programba.

- Az **Edit → Set Origin by Coordinates...** menüponttal külön párbeszédablak nyitható meg.
- A nullpont helye közvetlenül megadható X és Y koordináták beírásával; nem szükséges a rajzfelületen a kívánt pontra kattintani.
- A koordináták tizedesvesszővel vagy tizedesponttal is megadhatók.
- A korábban használt koordinátapárok előzménylistából újra kiválaszthatók.
- A koordináta-előzmények a FlatCAM beállításai között mentődnek, így később is visszahívhatók.
- A megadott pont kerül az új (0, 0) origó helyére.

### 7. EAGLE Excellon – projekt-visszatöltés javítása

- Az EAGLE Excellon fájlok automatikus 10× méretkorrekciójának projekt-visszatöltéskor történő kezelésének javítása.
- A projektből visszatöltött Excellon objektum felismeri, hogy a koordinátakorrekció már megtörtént.
- Megakadályozza, hogy a program a már korrigált koordinátákra még egyszer alkalmazza a 0,1-es skálázást.
- A szerszámátmérők változatlanok maradnak.

### 8. Egyedi G-code fejléc és buildinformációk

- Tomi Bp Edition azonosító a generált G-code fejlécében.
- A FlatCAM verziószámának és a kiadás nevének feltüntetése.
- A build dátumának központi, automatikus kezelése.
- GitHub repository hivatkozás feltüntetése.
- Központi build-információs modul (`appCommon/build_info.py`) használata.
- Az importált G-code exportálásakor a fejléc duplikálódásának elkerülése.

### 9. CNC Job – importált G-code szerszámátmérőjének szerkesztése

Az importált G-code-hoz tartozó szerszámátmérő a CNC Job felületén szerkeszthetővé vált.

- Az importált G-code fejlécéből a program felismeri és beolvassa a meglévő szerszámátmérőt.
- A felismert érték megjelenik a szerkeszthető szerszámátmérő-mezőben.
- A felhasználó módosíthatja az átmérőt, majd frissítheti a G-code fejlécét.
- Az eredeti szerszámátmérő megmarad a módosítási előzményekben.
- A módosító és a módosítás időpontja bekerül a fejlécbe.
- Ismételt módosításkor az aktuális átmérőadat frissül, nem keletkeznek ismétlődő aktív TOOL DIAMETER sorok.
- A G-code koordinátái és előtolási (F) értékei változatlanok maradnak.
- A módosítás a programban betöltött G-code-on történik; a fájl csak mentéskor vagy exportáláskor íródik át.

### 10. 3D Plot Area – koordinátakijelzés pozicionálásának javítása

- Javítva az eredeti Dx/Dy és X/Y koordinátakijelzés hibás függőleges pozicionálása a 3D-s rajzfelületen.
- A korábban részben a Plot Area felső széléből kilógó koordinátaértékek lejjebb kerültek, így a teljes kijelzés jól láthatóvá és olvashatóvá vált.
- Az eredeti VisPy HUD-megjelenítés és annak formázása megmaradt.
- A koordinátakijelzés és a hozzá tartozó háttér együtt mozdul.
- A koordinátaszámítás és az egérmozgás követése változatlan maradt.

## Telepítés röviden

A repository Python-forráskódot tartalmaz, nem önálló telepítőt. A függőségek telepítése után a program a forráskönyvtárból indítható.

### Windows – Python 3.8.10, 64 bit

A forráskönyvtárban nyiss egy CMD ablakot, majd hozd létre és aktiváld a virtuális környezetet:

```cmd
py -3.8 -m venv .venv
.venv\Scripts\activate
```

Telepítsd a repository-ban található, pontos verziókat rögzítő függőségeket:

```cmd
python -m pip install -r requirements.txt
```

Indítsd el a FlatCAM-et:

```cmd
python FlatCAM.py
```

A `requirements.txt` a Tomi Bp Edition jelenleg használt fejlesztői környezetének teljes csomaglistáját tartalmazza, a csomagok pontos verzióival. A lista a futtatáshoz és a forráskód továbbfejlesztéséhez használt környezetből készült; a `pip`, `setuptools` és `wheel` csomagokat is tartalmazza.

---

## 🇬🇧 English

# FlatCAM — Tomi Bp Edition

A community-enhanced version of FlatCAM BETA 8.994 for PCB design and CNC milling preparation.

This repository contains the FlatCAM 8.994 source code with workflow and user-interface improvements developed by Tomi Bp. It builds on the original FlatCAM project while retaining its architecture and dependencies.

The most important original improvement in Tomi Bp Edition is **NCC Tool-to-tool overlap**. During multi-tool copper clearing, it introduces a configurable overlap between the machining areas of successive tools. This helps prevent thin copper ridges and burrs from remaining along tool boundaries, improves continuity, and can reduce unnecessary machine time spent on repeated milling or manual cleanup.

This is an independent, unofficial community edition.

## Custom improvements

### 1. NCC Tool-to-tool overlap — the main feature of this edition

One of the critical points in multi-tool NCC machining is the transition between tools. If the smaller tool starts exactly where the area cleared by the previous, larger tool ends, thin copper ridges or burrs may remain along the boundary. Tomi Bp Edition addresses this with the **Tool-to-tool overlap** feature.

- The next, smaller tool overlaps the area already cleared by the previous, larger tool by the configured amount.
- The overlap is adjustable as a percentage of the tool width.
- This can reduce residual copper along tool boundaries, burr formation, and the need for manual cleanup.
- Smoother transitions support more consistent copper removal.
- A properly configured multi-tool workflow can reduce repeated milling caused by incompletely cleared areas and avoid unnecessary machine time.
- A separate Tool-to-tool overlap value can be saved for each tool diameter.
- The initial default overlap value is 60%.
- Profiles are saved using a separate **Save tool-to-tool overlap** button and are stored independently by tool diameter.

This is the primary functional improvement in this edition. It is not merely a user-interface convenience; it is intended to improve the quality and efficiency of multi-tool NCC machining.

### 2. Generate Geometry with All Tools

The NCC tool has a new **Generate Geometry with All Tools** action.

- The original **Generate Geometry** function continues to work with the selected tools.
- The new action generates geometry using every tool in the tool table, regardless of the current selection.
- It uses the existing NCC geometry-generation routine rather than a separate geometry algorithm.

### 3. NCC Board perimeter

- A separate **Board perimeter** option is available in the NCC interface.
- When enabled, the program adds the outer perimeter toolpath to the largest NCC tool that actually performs copper clearing.
- The current implementation derives the perimeter from the convex hull of the selected NCC reference geometry and offsets it outward by the tool radius.

### 4. EAGLE 10× Excellon coordinate correction

- The Excellon object includes an **EAGLE 10x coordinate correction** option.
- The correction applies a 0.1 scale to drill and slot coordinates.
- Tool diameters are not modified.
- The checkbox is enabled by default in the current source.
- A monochrome EAGLE icon is displayed beside the feature.

### 5. NCC interface refinements

The NCC interface layout and controls have been adjusted in several places, including the placement of the separate overlap-save control and the Board perimeter option.

### 6. Set Origin by Coordinates — set the origin using exact coordinates

In addition to setting the origin by clicking on the drawing canvas, the program now provides direct coordinate entry.

- Open the dialog from **Edit → Set Origin by Coordinates...**.
- Enter the desired X and Y coordinates directly; clicking the desired point on the canvas is no longer required.
- Coordinates can be entered using either a decimal comma or a decimal point.
- Previously used coordinate pairs are available in a history list for reuse.
- The coordinate history is saved in FlatCAM preferences and remains available later.
- The entered point becomes the new (0, 0) origin.

### 7. EAGLE Excellon — project restore correction

- Corrected the handling of automatic 10× scaling for EAGLE Excellon files when restoring a project.
- A restored Excellon object recognizes that its coordinate correction has already been applied.
- This prevents the 0.1 scaling from being applied a second time to coordinates that have already been corrected.
- Tool diameters remain unchanged.

### 8. Custom G-code header and build information

- Adds a Tomi Bp Edition identifier to generated G-code headers.
- Includes the FlatCAM version and edition name.
- Handles the build date centrally and automatically.
- Includes a link to the GitHub repository.
- Uses a central build-information module (`appCommon/build_info.py`).
- Prevents duplicate headers when imported G-code is exported.

### 9. CNC Job — edit the tool diameter of imported G-code

The tool diameter associated with imported G-code can now be edited from the CNC Job interface.

- The program detects and reads the existing tool diameter from the imported G-code header.
- The detected value is displayed in the editable tool-diameter field.
- The user can change the diameter and update the G-code header.
- The original tool diameter is retained in the modification history.
- The modifier and modification timestamp are recorded in the header.
- When the value is changed repeatedly, the active diameter information is updated instead of creating duplicate active `TOOL DIAMETER` lines.
- G-code coordinates and feed-rate (`F`) values remain unchanged.
- Changes are applied to the G-code loaded in the program; the source file is modified only when it is saved or exported.

### 10. 3D Plot Area – coordinate display positioning correction

- Fixed the incorrect vertical positioning of the original Dx/Dy and X/Y coordinate display in the 3D drawing area.
- The coordinate values, which previously extended partially beyond the upper edge of the Plot Area, have been moved down to ensure the entire display remains visible and readable.
- The original VisPy HUD rendering and formatting are preserved.
- The coordinate display and its background move together.
- Coordinate calculations and mouse-movement tracking remain unchanged.

## Quick installation

This repository contains Python source code, not a standalone installer. After installing the dependencies, the program can be launched from the source directory.

### Windows — Python 3.8.10, 64-bit

Open a CMD window in the source directory, then create and activate a virtual environment:

```cmd
py -3.8 -m venv .venv
.venv\\Scripts\\activate
```

Install the pinned dependencies listed in the repository:

```cmd
python -m pip install -r requirements.txt
```

Launch FlatCAM:

```cmd
python FlatCAM.py
```

The `requirements.txt` file contains the complete package list from the development environment currently used for Tomi Bp Edition, with exact package versions pinned. It reflects the environment used to run and further develop the source code, and also includes `pip`, `setuptools`, and `wheel`.
