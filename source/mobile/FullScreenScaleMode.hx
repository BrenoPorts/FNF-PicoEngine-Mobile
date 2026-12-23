package mobile;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.system.scaleModes.RatioScaleMode;

class FullScreenScaleMode extends RatioScaleMode
{
	override public function onMeasure(Width:Int, Height:Int):Void
	{
		if (Width <= 0 || Height <= 0)
		{
			super.onMeasure(Width, Height);
			return;
		}

		var baseWidth:Int = FlxG.initialWidth;
		var baseHeight:Int = FlxG.initialHeight;
		var targetWidth:Int = baseWidth;
		var targetHeight:Int = baseHeight;
		if (Width / Height >= baseWidth / baseHeight)
			targetWidth = Math.round(baseHeight * Width / Height);
		else
			targetHeight = Math.round(baseWidth * Height / Width);

		var oldWidth:Int = FlxG.width;
		var oldHeight:Int = FlxG.height;
		@:privateAccess
		{
			FlxG.width = targetWidth;
			FlxG.height = targetHeight;
		}
		if (FlxG.cameras != null)
		{
			for (camera in FlxG.cameras.list)
			{
				if (camera == null || !isFullCamera(camera, oldWidth, oldHeight))
					continue;
				camera.width = targetWidth;
				camera.height = targetHeight;
			}
		}

		gameSize.set(Width, Height);
		updateDeviceSize(Width, Height);
		updateScaleOffset();
		updateGamePosition();
	}

	static function isFullCamera(camera:FlxCamera, oldWidth:Int, oldHeight:Int):Bool
	{
		if (camera.x != 0 || camera.y != 0)
			return false;
		return (camera.width == oldWidth && camera.height == oldHeight)
			|| (camera.width == FlxG.initialWidth && camera.height == FlxG.initialHeight);
	}
}
