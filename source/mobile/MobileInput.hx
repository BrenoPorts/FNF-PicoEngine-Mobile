package mobile;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.input.FlxInput.FlxInputState;
import flixel.input.touch.FlxTouch;
import mobile.TouchUtil.SwipeDirection;

class MobileInput
{
	static var blockers:Array<FlxSprite> = [];
	static var swipeStates:Array<FlxState> = [];
	static var injected:Map<String, Int> = new Map<String, Int>();
	static var frame:Int = 0;
	static var initialized:Bool = false;

	public static var currentFrame(get, never):Int;

	static inline function get_currentFrame():Int{
		return frame;
	}

	public static function init():Void{
		if(initialized){
			return;
		}
		initialized = true;
		FlxG.signals.preUpdate.add(onPreUpdate);
		ExternalInput.init();
		TouchPointerPlugin.initialize();
		FlxG.mouse.cursorContainer.alpha = 0;
	}

	static function onPreUpdate():Void{
		frame++;
		TouchUtil.updateDrags();
	}

	public static function addBlocker(sprite:FlxSprite):Void{
		if(!blockers.contains(sprite)){
			blockers.push(sprite);
		}
	}

	public static function removeBlocker(sprite:FlxSprite):Void{
		blockers.remove(sprite);
	}

	public static function addSwipeState(state:FlxState):Void{
		if(!swipeStates.contains(state)){
			swipeStates.push(state);
		}
	}

	public static function removeSwipeState(state:FlxState):Void{
		swipeStates.remove(state);
	}

	public static function inject(input:String):Void{
		injected.set(input, frame + 1);
	}

	public static function isBlocked(touch:FlxTouch):Bool{
		if(ExternalInput.touchDisabled){
			return true;
		}
		for(blocker in blockers){
			if(blocker.exists && blocker.visible && touch.overlaps(blocker, blocker.getCameras()[0])){
				return true;
			}
		}
		return false;
	}

	public static function topState():FlxState{
		var state:FlxState = FlxG.state;
		while(state != null && state.subState != null){
			state = state.subState;
		}
		return state;
	}

	public static function check(input:String, state:FlxInputState):Bool{
		var top:FlxState = topState();

		if(state == JUST_PRESSED || state == PRESSED){
			#if android
			if(state == JUST_PRESSED && (input == "back" || input == "pause") && FlxG.android.justReleased.BACK){
				return true;
			}
			#end

			if(injected.get(input) == frame){
				return true;
			}

			if(swipeStates.contains(top)){
				var swiped:Bool = switch(input){
					case "ui_up": TouchUtil.swipe(SwipeDirection.DOWN);
					case "ui_down": TouchUtil.swipe(SwipeDirection.UP);
					case "ui_left": TouchUtil.swipe(SwipeDirection.RIGHT);
					case "ui_right": TouchUtil.swipe(SwipeDirection.LEFT);
					default: false;
				}
				if(swiped){
					return true;
				}
			}
		}

		return Hitbox.check(input, state, top);
	}

	public static function anyTouchJustPressed():Bool{
		for(touch in FlxG.touches.list){
			if(touch.justPressed && !isBlocked(touch)){
				return true;
			}
		}
		return false;
	}
}
