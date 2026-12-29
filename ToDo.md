# ToDo

## 05/03/2026
- [X] Weird FlxG.sound.music corruption when trying to play a base game song? **Fixed 19/03/2026**
- [X] Random crash when a noteCallBack is called (Only happens after reloading PlayState). **Fixed 06/03/2026**
- [X] ChartingState not detecting itself notes correctly + Not saving correctly. **Fixed 06/03/2026**

## 07/03/2026
- [X] Fix Simple Hold Renderer clipRect **Fixed 10/03/2026**

## 08/03/2026
- [X] Fix Modchart Editor crashing. **Fixed 10/03/2026**
- [X] Flx Notes not regenerating in Modchart Editor. **Fixed 10/03/2026**

## 21/03/2026
- [X] Fix ghost animations not working correctly with characters using texture atlas. **Fixed 22/03/2026**
- [X] Reimplement multiatlas on characters. **Done 22/03/2026**

## 23/03/2026
- [X] Improve HScript error handler (Script path, line of the error and specific error, not always Null Object Reference)
- [X] Reimplement Enum Abstracts to Interp.

## 26/03/2026
- [X] FM remove adapter and integrate it completely (Since FM is not updating anymore) **Done 26/03/2026**

## 04/04/2026
- [ ] ~~Use Funkin Crew libraries~~ **Not a good idea**

## 05/04/2026
- [X] Make ProxyField equivalent (CopyField) **Done 06/04/2026**

## 06/04/2026
- [X] Make CopyField compatible with modchart. **Fixed 08/04/2026 - Just dont create new PlayFields after Manager**
- [X] Make PlayField's variables affect its notes, not only strums. **Done 08/04/2026**

## 29/06/2026
- [X] Fix lag on sustain notes when using perspective (Most probably the shader's fault) **Fixed somehow? 01/07/2026**

# 20/12/2026
- [ ] Document everything (Boring part)

# 23/12/2026
- [X] Fix Modchart Editor grid not adapting to BPM changes (Delete ChartingGridSprite) **Fixed 24/12/2026**
- [X] Fix rare bug where arrow path meshes get abandoned **I think its fixed? 29/12/2026**
- [X] Fix memory leak related to custom sustain drawing **Fixed 23/12/2026**
- [X] Posibly modify moonchart so scroll speed and velocity changes from OSU charts are parsed too? (Velocity Scroll changes from osu are Non-Destructive) **Done 27/12/2026 (It wasn't THAT hard)**
- [X] Fix moonchart detecting a space at the start of each song name from osu charts ("Title: SongName" the space at the start is detected too) **Fixed 27/12/2026 (This was the easy one)**
- [X] Fix chart editor's custom event UI elements not being added at the right z-indexes **Fixed 28/12/2026 (Just add them in inverse order)**
- [X] Fix chart editor crashing when opening a song with a pixel stage without loading the song on PlayState previously **Fixed 28/12/2026 (It was a dumb fix)**
- [X] Fix sustains being able to stretch from +inf to -inf (To make tangents smooth) **Fixed 25/12/2026**
- [X] Fix the whole sustain having the same scale instead of scale per sample. **Fixed 25/12/2026 (Oh my god this looks so much better)**

# 25/12/2026
- [X] Make new Path clases (Should fix all previous problems with paths) **Done 29/12/2026**
- [X] Finish the new BPM shit, I left 2 different BPM handling methods **Done 25/12/2026**