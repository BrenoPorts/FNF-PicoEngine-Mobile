package mobile;

import flixel.FlxBasic;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.util.FlxColor;

class MobileControls
{
	static inline var MARGIN:Int = 10;
	static inline var PAUSE_MARGIN:Int = 35;

	public static function createCamera():FlxCamera{
		var camera:FlxCamera = new FlxCamera();
		camera.bgColor = FlxColor.TRANSPARENT;
		FlxG.cameras.add(camera, false);
		return camera;
	}

	public static function destroyCamera(camera:FlxCamera):Void{
		if(camera != null && FlxG.cameras.list.contains(camera)){
			FlxG.cameras.remove(camera);
		}
	}

	public static function createBackButton(owner:FlxState, camera:FlxCamera):MobileButton{
		var button:MobileButton = new MobileButton("backButton", "back", "back", 0.65);
		button.owner = owner;
		button.setPosition(FlxG.width - button.width - MARGIN, FlxG.height - button.height - MARGIN);
		button.cameras = [camera];
		return button;
	}

	public static function createPauseButton(owner:FlxState, camera:FlxCamera):MobileButton{
		var button:MobileButton = new MobileButton("pauseButton", "pause", "pause", 0.8);
		button.owner = owner;
		button.hideWhenCovered = true;
		button.setPosition(FlxG.width - button.width - PAUSE_MARGIN, PAUSE_MARGIN);
		button.cameras = [camera];
		return button;
	}

	public static function createPauseCircle(button:MobileButton, camera:FlxCamera):FlxSprite{
		var circle:FlxSprite = new PauseCircle(button);
		circle.setPosition(button.x + button.width / 2 - circle.width / 2, button.y + button.height / 2 - circle.height / 2);
		circle.cameras = [camera];
		return circle;
	}

	public static function handleList(owner:FlxState, items:Array<FlxBasic>, selected:Int, change:Int->Void, ?camera:FlxCamera):Void{
		if(owner != MobileInput.topState()){
			return;
		}

		var index:Int = TouchUtil.tappedIndex(items, camera != null ? camera : TouchUtil.getStateCamera(owner));
		if(index == -1){
			return;
		}

		if(index == selected){
			MobileInput.inject("accept");
		}
		else{
			Haptics.select();
			change(index - selected);
		}
	}

	public static function tappedOwnerIndex(owner:FlxState, items:Array<FlxBasic>, ?camera:FlxCamera):Int{
		if(owner != MobileInput.topState()){
			return -1;
		}
		return TouchUtil.tappedIndex(items, camera != null ? camera : TouchUtil.getStateCamera(owner));
	}

	public static function handleChoice(owner:FlxState, isYes:Bool, ?yes:FlxBasic, ?no:FlxBasic):Void{
		if(owner != MobileInput.topState()){
			return;
		}
		var camera:FlxCamera = TouchUtil.getStateCamera(owner);
		var tappedYes:Bool = yes != null && TouchUtil.tapped(yes, camera);
		var tappedNo:Bool = no != null && TouchUtil.tapped(no, camera);
		if(!tappedYes && !tappedNo){
			return;
		}
		MobileInput.inject(tappedYes == isYes ? "accept" : "ui_left");
	}

	public static function handleHalves(owner:FlxState, isLeft:Bool):Void{
		if(owner != MobileInput.topState()){
			return;
		}
		var point:flixel.math.FlxPoint = TouchUtil.tapPosition(TouchUtil.getStateCamera(owner));
		if(point == null){
			return;
		}
		MobileInput.inject((point.x < FlxG.width / 2) == isLeft ? "accept" : "ui_left");
		point.put();
	}

	public static function handleTap(owner:FlxState, ?object:FlxBasic, input:String = "accept", ?camera:FlxCamera):Bool{
		if(owner != MobileInput.topState() || !TouchUtil.tapped(object, camera != null ? camera : TouchUtil.getStateCamera(owner))){
			return false;
		}
		MobileInput.inject(input);
		return true;
	}
}

class PauseCircle extends FlxSprite
{
	var button:MobileButton;

	public function new(button:MobileButton){
		super();
		this.button = button;
		loadGraphic(Paths.image("mobile/pauseCircle"));
		scale.set(0.84, 0.8);
		updateHitbox();
		scrollFactor.set();
		antialiasing = true;
		alpha = 0.1;
	}

	override function draw():Void{
		if(button == null || !button.isShown()){
			return;
		}
		super.draw();
	}
}
