package mobile;

import flixel.FlxG;
import flixel.FlxState;

class InitState extends FlxState
{
	override function create():Void
	{
		super.create();
		funkin.utils.windows.Main.initMobile();
		FlxG.switchState(new funkin.states.TitleMenuState());
	}
}
