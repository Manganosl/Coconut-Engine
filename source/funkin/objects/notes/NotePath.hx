package funkin.objects.notes;

import flixel.util.FlxColor;
import funkin.game.modchart.ModManager;
import funkin.game.modchart.math.DrawInstruction;
import funkin.objects.audio.MeshRender;

class NotePath extends MeshRender {
	static var noExclusions:Array<String> = [];

	public var lane:Int;

	var group:NotePathGroup;
	var modManager:ModManager;
	var strum:StrumNote;
	var player:Int = 0;
	var beat:Float = 0;
	var songPosition:Float = 0;
	var songSpeed:Float = 1;
	var maxTimeDiff:Float = 0;
	var centerX:Float = 0;
	var centerY:Float = 0;

	var vecCache:DrawInstruction = new DrawInstruction();

	var pointX:Array<Float> = [];
	var pointY:Array<Float> = [];
	var pointAlpha:Array<Float> = [];
	var pointGlowR:Array<Float> = [];
	var pointGlowG:Array<Float> = [];
	var pointGlowB:Array<Float> = [];
	var pointCount:Int = 0;
	var pathLength:Float = 0;
	var stopped:Bool = false;

	var evalX:Float = 0;
	var evalY:Float = 0;
	var evalAlpha:Float = 1;
	var evalGlowR:Float = 0;
	var evalGlowG:Float = 0;
	var evalGlowB:Float = 0;

	public function new(lane:Int, group:NotePathGroup){
		super(0, 0, FlxColor.WHITE);
		this.lane = lane;
		this.group = group;
		alpha = 0;
	}

	override public function destroy(){
		group = null;
		modManager = null;
		strum = null;
		pointX = null;
		pointY = null;
		pointAlpha = null;
		pointGlowR = null;
		pointGlowG = null;
		pointGlowB = null;
		super.destroy();
	}

	function buildMesh(){
		restart();

		if(pointCount < 2){
			finish();
			return;
		}

		final half:Float = group.thickness * 0.5;
		final baseColor:Int = group.color;
		final baseRed:Int = (baseColor >> 16) & 0xFF;
		final baseGreen:Int = (baseColor >> 8) & 0xFF;
		final baseBlue:Int = baseColor & 0xFF;

		var sideX:Float = 0;
		var sideY:Float = half;

		for(i in 0...pointCount){
			final before:Int = i > 0 ? i - 1 : i;
			final after:Int = i < pointCount - 1 ? i + 1 : i;
			final dirX:Float = pointX[after] - pointX[before];
			final dirY:Float = pointY[after] - pointY[before];
			final dirLength:Float = Math.sqrt(dirX * dirX + dirY * dirY);
			if(dirLength > 0.001){
				sideX = -dirY / dirLength * half;
				sideY = dirX / dirLength * half;
			}

			final red:Int = Std.int(baseRed + (255 - baseRed) * pointGlowR[i]);
			final green:Int = Std.int(baseGreen + (255 - baseGreen) * pointGlowG[i]);
			final blue:Int = Std.int(baseBlue + (255 - baseBlue) * pointGlowB[i]);
			final color:Int = (Std.int(pointAlpha[i] * 255) << 24) | (red << 16) | (green << 8) | blue;

			final left:Int = build_vertex(pointX[i] + sideX, pointY[i] + sideY);
			final right:Int = build_vertex(pointX[i] - sideX, pointY[i] - sideY);
			set_vertex_color(left, color);
			set_vertex_color(right, color);

			if(i > 0){
				add_tri(left - 2, right - 2, left);
				add_tri(right - 2, right, left);
			}
		}

		finish();
	}

	public function hide(){
		clear();
		visible = false;
	}

	public function rebuild(strum:StrumNote, modManager:ModManager, player:Int, beat:Float, songPosition:Float, playbackRate:Float, songSpeed:Float, spawnTime:Float, camL:Float, camT:Float, camR:Float, camB:Float){
		alpha = group.show ? 0.75 : 1 - alphaMult;
		if (alpha == 0) return;

		var maxTimeDiff:Float = spawnTime * playbackRate;
		if (songSpeed < 1) maxTimeDiff /= songSpeed;

		this.strum = strum;
		this.modManager = modManager;
		this.player = player;
		this.beat = beat;
		this.songPosition = songPosition;
		this.songSpeed = songSpeed;
		this.maxTimeDiff = maxTimeDiff;
		centerX = strum.width * 0.5;
		centerY = strum.height * 0.5;

		evalPoint(1);
		final endX:Float = evalX;
		final endY:Float = evalY;
		final endAlpha:Float = evalAlpha;
		final endGlowR:Float = evalGlowR;
		final endGlowG:Float = evalGlowG;
		final endGlowB:Float = evalGlowB;

		final spawnX:Float = endX - centerX;
		final spawnY:Float = endY - centerY;
		final receptorX:Float = strum.modPos.x;
		final receptorY:Float = strum.modPos.y;

		final boxLeft:Float = Math.min(spawnX, receptorX);
		final boxRight:Float = Math.max(spawnX, receptorX);
		final boxTop:Float = Math.min(spawnY, receptorY);
		final boxBottom:Float = Math.max(spawnY, receptorY);

		final onScreen:Bool = boxRight >= camL && boxLeft <= camR && boxBottom >= camT && boxTop <= camB;
		visible = onScreen;
		if (!onScreen) return;

		var baseSegments:Int = group.baseSegments;
		if (baseSegments < 1) baseSegments = 1;
		var maxDepth:Int = 0;
		while (baseSegments * (1 << maxDepth) < group.samples && maxDepth < 8) maxDepth++;

		pointCount = 0;
		pathLength = 0;
		stopped = false;

		evalPoint(0);
		var prevT:Float = 0;
		var prevX:Float = evalX;
		var prevY:Float = evalY;
		var prevAlpha:Float = evalAlpha;
		var prevGlowR:Float = evalGlowR;
		var prevGlowG:Float = evalGlowG;
		var prevGlowB:Float = evalGlowB;
		addPoint(prevX, prevY, prevAlpha, prevGlowR, prevGlowG, prevGlowB);

		for(step in 1...baseSegments + 1){
			if (stopped) break;

			final nextT:Float = step / baseSegments;
			var nextX:Float = endX;
			var nextY:Float = endY;
			var nextAlpha:Float = endAlpha;
			var nextGlowR:Float = endGlowR;
			var nextGlowG:Float = endGlowG;
			var nextGlowB:Float = endGlowB;

			if(step < baseSegments){
				evalPoint(nextT);
				nextX = evalX;
				nextY = evalY;
				nextAlpha = evalAlpha;
				nextGlowR = evalGlowR;
				nextGlowG = evalGlowG;
				nextGlowB = evalGlowB;
			}

			refine(prevT, prevX, prevY, prevAlpha, prevGlowR, prevGlowG, prevGlowB, nextT, nextX, nextY, nextAlpha, nextGlowR, nextGlowG, nextGlowB, maxDepth);

			prevT = nextT;
			prevX = nextX;
			prevY = nextY;
			prevAlpha = nextAlpha;
			prevGlowR = nextGlowR;
			prevGlowG = nextGlowG;
			prevGlowB = nextGlowB;
		}

		buildMesh();
	}

	function evalPoint(t:Float){
		var timeDiff:Float = maxTimeDiff * t;
		var visualDiff:Float = 0;
		var time:Float = 0;

		if(t > 0){
			time = songPosition + timeDiff;
			visualDiff = modManager.getVisPos(songPosition, time, songSpeed);
		} else {
			timeDiff = 0;
		}

		final pos = modManager.applyPathPoint(visualDiff, modManager.getPos(time, visualDiff, timeDiff, beat, strum.noteData, player, strum, noExclusions, vecCache), strum.noteData, player);
		evalX = pos.x + centerX;
		evalY = pos.y + strum.y - 50 + centerY;
		evalAlpha = clampUnit(pos.alpha);
		evalGlowR = clampUnit(pos.glowR);
		evalGlowG = clampUnit(pos.glowG);
		evalGlowB = clampUnit(pos.glowB);
	}

	static inline function clampUnit(value:Float){
		return value < 0 ? 0 : (value > 1 ? 1 : value);
	}

	function refine(t0:Float, x0:Float, y0:Float, a0:Float, r0:Float, g0:Float, b0:Float, t1:Float, x1:Float, y1:Float, a1:Float, r1:Float, g1:Float, b1:Float, depth:Int){
		if (stopped) return;

		if(depth > 0){
			final midT:Float = (t0 + t1) * 0.5;
			evalPoint(midT);
			final midX:Float = evalX;
			final midY:Float = evalY;
			final midAlpha:Float = evalAlpha;
			final midGlowR:Float = evalGlowR;
			final midGlowG:Float = evalGlowG;
			final midGlowB:Float = evalGlowB;

			if (!Math.isFinite(midX) || !Math.isFinite(midY))
			{
				stopped = true;
				return;
			}

			final chordX:Float = x1 - x0;
			final chordY:Float = y1 - y0;
			final chordLength:Float = Math.sqrt(chordX * chordX + chordY * chordY);
			var offLine:Float;
			if (chordLength < 0.001)
			{
				final toMidX:Float = midX - x0;
				final toMidY:Float = midY - y0;
				offLine = Math.sqrt(toMidX * toMidX + toMidY * toMidY);
			}
			else
			{
				offLine = Math.abs((midX - x0) * chordY - (midY - y0) * chordX) / chordLength;
			}

			final alphaChange:Float = Math.abs(midAlpha - (a0 + a1) * 0.5);
			final glowChange:Float = Math.max(Math.abs(midGlowR - (r0 + r1) * 0.5), Math.max(Math.abs(midGlowG - (g0 + g1) * 0.5), Math.abs(midGlowB - (b0 + b1) * 0.5)));

			if (offLine > group.tolerance || alphaChange > group.colorTolerance || glowChange > group.colorTolerance)
			{
				refine(t0, x0, y0, a0, r0, g0, b0, midT, midX, midY, midAlpha, midGlowR, midGlowG, midGlowB, depth - 1);
				refine(midT, midX, midY, midAlpha, midGlowR, midGlowG, midGlowB, t1, x1, y1, a1, r1, g1, b1, depth - 1);
				return;
			}
		}

		addPoint(x1, y1, a1, r1, g1, b1);
	}

	function addPoint(x:Float, y:Float, alpha:Float, glowR:Float, glowG:Float, glowB:Float):Void
	{
		if (!Math.isFinite(x) || !Math.isFinite(y))
		{
			stopped = true;
			return;
		}

		if (pointCount > 0)
		{
			final last:Int = pointCount - 1;
			final dx:Float = x - pointX[last];
			final dy:Float = y - pointY[last];
			final segment:Float = Math.sqrt(dx * dx + dy * dy);
			final maxLength:Float = group.maxLength;

			if (maxLength > 0 && pathLength + segment > maxLength)
			{
				final t:Float = segment > 0.001 ? (maxLength - pathLength) / segment : 0;
				x = pointX[last] + dx * t;
				y = pointY[last] + dy * t;
				alpha = pointAlpha[last] + (alpha - pointAlpha[last]) * t;
				glowR = pointGlowR[last] + (glowR - pointGlowR[last]) * t;
				glowG = pointGlowG[last] + (glowG - pointGlowG[last]) * t;
				glowB = pointGlowB[last] + (glowB - pointGlowB[last]) * t;
				stopped = true;
			}
			else
			{
				pathLength += segment;
			}
		}

		pointX[pointCount] = x;
		pointY[pointCount] = y;
		pointAlpha[pointCount] = alpha;
		pointGlowR[pointCount] = glowR;
		pointGlowG[pointCount] = glowG;
		pointGlowB[pointCount] = glowB;
		pointCount++;
	}
}
