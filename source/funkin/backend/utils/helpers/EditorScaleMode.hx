package funkin.backend.utils.helpers;

import flixel.FlxCamera;
import flixel.system.scaleModes.StageSizeScaleMode;

@:access(flixel.FlxG)
class EditorScaleMode extends StageSizeScaleMode {
	public static var growth:Float = 0.25;

	override public function onMeasure(Width:Int, Height:Int){
		var oldWidth:Int = FlxG.width;
		var oldHeight:Int = FlxG.height;
		var fullCameras:Array<FlxCamera> = [];

		for(camera in FlxG.cameras.list){
			if(camera != FlxG.camera && camera.width == oldWidth && camera.height == oldHeight)
				fullCameras.push(camera);
		}

		var editorScale:Float = 1 + ((Height / FlxG.initialHeight) - 1) * growth;
		if(editorScale < 1) editorScale = 1;

		FlxG.width = Math.ceil(Width / editorScale);
		FlxG.height = Math.ceil(Height / editorScale);
		scale.set(editorScale, editorScale);
		FlxG.game.x = FlxG.game.y = 0;

		if(FlxG.camera != null){
			var oldW = FlxG.camera.width;
			var oldH = FlxG.camera.height;
			var newW = Math.ceil(FlxG.width / FlxG.camera.zoom);
			var newH = Math.ceil(FlxG.height / FlxG.camera.zoom);

			FlxG.camera.setSize(newW, newH);
			FlxG.camera.flashSprite.x += (newW - oldW) / 2;
			FlxG.camera.flashSprite.y += (newH - oldH) / 2;
		}

		for(camera in fullCameras)
			camera.setSize(Math.ceil(FlxG.width / camera.zoom), Math.ceil(FlxG.height / camera.zoom));
	}
}