package funkin.objects.notes;

import flixel.group.FlxGroup.FlxTypedGroup;
import funkin.game.modchart.ModManager;

/**
 * Super cool class that will handle the paths instead of having everything inside PlayField
 */
class NotePathGroup extends FlxTypedGroup<NotePath> {
	public var field:PlayField;
	public var show:Bool = false;
	public var samples:Int = 40;
	public var baseSegments:Int = 6;
	public var tolerance:Float = 0.75;
	public var colorTolerance:Float = 0.04;
	public var thickness:Float = 3.5;
	public var cameraMargin:Float = 48;
	public var maxLength:Float = 1450;
	public var color:Int = 0xFFFFFFFF;

	var paths:Map<Int, NotePath> = [];

	public function new(field:PlayField){
		super();
		this.field = field;
	}

	override public function destroy(){
		paths.clear();
		field = null;
		super.destroy();
	}

	public function findPath(lane:Int){
		return paths.get(lane);
	}

	public function getPath(lane:Int){
		var path = paths.get(lane);
		if(path == null){
			path = new NotePath(lane, this);
			path.cameras = cameras;
			add(path);
			paths.set(lane, path);
		}
		return path;
	}

	public function hideFrom(keyCount:Int){
		for(lane => path in paths){
			if(lane < keyCount) continue;
			path.hide();
		}
	}

	public function updatePaths(beat:Float, songPosition:Float, playbackRate:Float, songSpeed:Float, spawnTime:Float, camBaseL:Float, camBaseT:Float, camBaseR:Float, camBaseB:Float){
		final modManager = ModManager.instance;
		if(modManager == null){
			visible = false;
			return;
		}

		final camL:Float = camBaseL - cameraMargin;
		final camT:Float = camBaseT - cameraMargin;
		final camR:Float = camBaseR + cameraMargin;
		final camB:Float = camBaseB + cameraMargin;

		for(path in paths)
			path.visible = false;

		if(field.exists && field.alive){
			for(strum in field.members){
				if(strum != null && strum.exists && strum.alive && !strum.leaving)
					getPath(strum.noteData).rebuild(strum, modManager, field.player, beat, songPosition, playbackRate, songSpeed, spawnTime, camL, camT, camR, camB);
			}
		}
		visible = true;
	}
}