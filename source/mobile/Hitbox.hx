package mobile;

import flixel.FlxBasic;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.input.FlxInput.FlxInputState;
import flixel.math.FlxPoint;

class Hitbox extends FlxBasic
{
	public static var instance:Hitbox;

	public static var ARROWS_SCALE_FACTOR:Float = 1.95;
	public static var ARROWS_SPACING_FACTOR:Float = 2.8;
	public static var ARROWS_X_OFFSET:Float = 48;
	public static var ARROWS_SHIFT:Float = 35;
	public static var ARROWS_CENTER_OFFSET:Float = 42;
	public static var ARROWS_Y_OFFSET:Float = 24;
	public static var ARROWS_BOTTOM_RATIO:Float = 0.95;
	public static var ARROWS_HIT_WIDTH:Float = 2.7;
	public static var ARROWS_HIT_HEIGHT:Float = 8;
	public static var ARROWS_HIT_TOP:Float = 220;
	public static var STICKY_SLACK:Float = 30;
	public static var SWITCH_HYSTERESIS:Float = 0.18;
	public static var MAX_QUEUED_PRESSES:Int = 2;
	public static var OPPONENT_MINI_SCALE:Float = 0.4;
	public static final INPUTS:Array<String> = ["note_left", "note_down", "note_up", "note_right"];
	public static var OPPONENT_X_OFFSET:Float = 30;

	public var keyCount(default, null):Int = 4;

	public var arrowTargets:Void->Array<FlxSprite> = null;
	public var arrowCamera:FlxCamera = null;

	public var owner:FlxState = null;

	var pressedLanes:Array<Bool> = [];
	var justPressedLanes:Array<Bool> = [];
	var justReleasedLanes:Array<Bool> = [];
	var lastPressedLanes:Array<Bool> = [];
	var queuedPresses:Array<Int> = [];

	var touchLanes:Map<Int, Int> = new Map();
	var blockedTouches:Map<Int, Bool> = new Map();

	var lastFrame:Int = -1;

	public function new(keyCount:Int = 4)
	{
		super();
		instance = this;
		setKeyCount(keyCount);
	}

	public static function isArrowsMode():Bool
		return #if mobile !ExternalInput.connected #else false #end;

	public static function getArrowsAmplification():Float
	{
		var initialRatio = FlxG.initialWidth / FlxG.initialHeight;
		if (initialRatio <= 0 || FlxG.height <= 0)
			return 1;
		return (FlxG.width / FlxG.height) / initialRatio;
	}

	public static function getArrowsScale():Float
		return FlxG.initialWidth > 0 ? ARROWS_SCALE_FACTOR * FlxG.initialHeight / FlxG.initialWidth : 1;

	public static function getArrowsSpacing():Float
		return FlxG.initialWidth > 0 ? ARROWS_SPACING_FACTOR * FlxG.initialHeight / FlxG.initialWidth : 1;

	public static function getOpponentScale():Float
		return OPPONENT_MINI_SCALE * getArrowsAmplification();

	public function setKeyCount(count:Int)
	{
		if (count < 1)
			count = 1;
		keyCount = count;
		touchLanes.clear();
		pressedLanes = [for (_ in 0...keyCount) false];
		justPressedLanes = [for (_ in 0...keyCount) false];
		justReleasedLanes = [for (_ in 0...keyCount) false];
		lastPressedLanes = [for (_ in 0...keyCount) false];
		queuedPresses = [for (_ in 0...keyCount) 0];
	}

	public function ensureKeyCount(count:Int)
	{
		if (count != keyCount && count > 0)
			setKeyCount(count);
	}

	function refresh()
	{
		if (lastFrame == MobileInput.currentFrame)
			return;
		lastFrame = MobileInput.currentFrame;

		for (i in 0...keyCount)
		{
			lastPressedLanes[i] = pressedLanes[i];
			pressedLanes[i] = false;
			justPressedLanes[i] = false;
			justReleasedLanes[i] = false;
		}

		var currentLanes:Map<Int, Int> = new Map();
		if (ExternalInput.touchDisabled)
		{
			touchLanes = currentLanes;
			blockedTouches.clear();
			for (i in 0...keyCount)
			{
				queuedPresses[i] = 0;
				if (lastPressedLanes[i])
					justReleasedLanes[i] = true;
			}
			return;
		}
		var world = FlxPoint.get();
		var camera = getArrowCamera();

		#if FLX_TOUCH
		for (touch in FlxG.touches.list)
		{
			if (touch.pressed || touch.justPressed)
			{
				touch.getWorldPosition(camera, world);
				processPointer(touch.touchPointID, MobileInput.isBlocked(touch), world.x, world.y, touch.justPressed, currentLanes);
			}
			else if (touch.justReleased && !touchLanes.exists(touch.touchPointID))
			{
				touch.getWorldPosition(camera, world);
				processPointer(touch.touchPointID, MobileInput.isBlocked(touch), world.x, world.y, true, new Map());
			}
		}
		#end

		world.put();
		touchLanes = currentLanes;
		for (id in [for (key in blockedTouches.keys()) key])
			if (!currentLanes.exists(id))
				blockedTouches.remove(id);

		for (i in 0...keyCount)
		{
			if (!justPressedLanes[i] && queuedPresses[i] > 0)
			{
				queuedPresses[i]--;
				justPressedLanes[i] = true;
			}
			if (justPressedLanes[i])
				pressedLanes[i] = true;
			if (lastPressedLanes[i] && !pressedLanes[i])
				justReleasedLanes[i] = true;
		}
	}

	function processPointer(id:Int, blocked:Bool, worldX:Float, worldY:Float, justPressed:Bool, currentLanes:Map<Int, Int>)
	{
		if (justPressed)
			blockedTouches.remove(id);
		if (blockedTouches.exists(id))
		{
			currentLanes.set(id, -1);
			return;
		}
		if (blocked)
		{
			if (justPressed)
			{
				blockedTouches.set(id, true);
				currentLanes.set(id, -1);
			}
			return;
		}

		var previous = touchLanes.exists(id) ? touchLanes.get(id) : -1;
		var lane = -1;
		if (previous >= 0 && previous < keyCount && !justPressed)
			lane = resolveHeldLane(previous, worldX, worldY);
		else
			lane = getLaneAt(worldX, worldY);
		if (lane < 0 || lane >= keyCount)
			return;

		var newPress = justPressed || (previous != lane && !lastPressedLanes[lane]);
		if (newPress && justPressedLanes[lane])
		{
			if (justPressed && queuedPresses[lane] < MAX_QUEUED_PRESSES)
				queuedPresses[lane]++;
		}
		else if (newPress)
			justPressedLanes[lane] = true;
		pressedLanes[lane] = true;
		currentLanes.set(id, lane);
	}

	function resolveHeldLane(previous:Int, worldX:Float, worldY:Float):Int
	{
		var lane = getLaneAt(worldX, worldY);
		if (lane < 0 || lane == previous)
			return previous;
		var targets = arrowTargets != null ? arrowTargets() : null;
		if (targets == null || previous >= targets.length || lane >= targets.length)
			return lane;
		var previousTarget = targets[previous];
		var laneTarget = targets[lane];
		if (previousTarget == null || laneTarget == null)
			return lane;
		var camera = getArrowCamera();
		var point = FlxPoint.get();
		previousTarget.getScreenPosition(point, camera);
		var previousCenter = point.x + previousTarget.width / 2;
		laneTarget.getScreenPosition(point, camera);
		var laneCenter = point.x + laneTarget.width / 2;
		point.put();
		var previousDistance = Math.abs(worldX - previousCenter);
		var laneDistance = Math.abs(worldX - laneCenter);
		var margin = Math.max(STICKY_SLACK, Math.abs(laneCenter - previousCenter) * SWITCH_HYSTERESIS);
		return laneDistance + margin < previousDistance ? lane : previous;
	}

	function getArrowCamera():FlxCamera
		return arrowCamera != null ? arrowCamera : FlxG.camera;

	function getLaneAt(worldX:Float, worldY:Float, slack:Float = 0):Int
	{
		if (arrowTargets == null)
			return -1;
		var targets = arrowTargets();
		if (targets == null)
			return -1;

		var camera = getArrowCamera();
		var point = FlxPoint.get();
		var best = -1;
		var bestDistance = Math.POSITIVE_INFINITY;
		for (i => target in targets)
		{
			if (target == null || !target.exists || !target.visible || i >= keyCount)
				continue;
			target.getScreenPosition(point, camera);
			var centerX = point.x + target.width / 2;
			var halfWidth = target.width * ARROWS_HIT_WIDTH / 2 + slack;
			var top = point.y - ARROWS_HIT_TOP - slack;
			var bottom = point.y - ARROWS_HIT_TOP + target.height * ARROWS_HIT_HEIGHT + slack;
			if (worldX < centerX - halfWidth || worldX > centerX + halfWidth || worldY < top || worldY > bottom)
				continue;
			var distance = Math.abs(worldX - centerX);
			if (distance < bestDistance)
			{
				bestDistance = distance;
				best = i;
			}
		}
		point.put();
		return best;
	}

	public function pressed(lane:Int):Bool
	{
		refresh();
		return lane >= 0 && lane < keyCount && pressedLanes[lane];
	}

	public function justPressed(lane:Int):Bool
	{
		refresh();
		return lane >= 0 && lane < keyCount && justPressedLanes[lane];
	}

	public function justReleased(lane:Int):Bool
	{
		refresh();
		return lane >= 0 && lane < keyCount && justReleasedLanes[lane];
	}

	public static function check(input:String, state:FlxInputState, top:FlxState):Bool
	{
		if (instance == null || !instance.exists || instance.owner != top)
			return false;
		var lane = INPUTS.indexOf(input);
		if (lane == -1)
			return false;
		return switch (state)
		{
			case PRESSED: instance.pressed(lane);
			case JUST_PRESSED: instance.justPressed(lane);
			case JUST_RELEASED: instance.justReleased(lane);
			case RELEASED: !instance.pressed(lane);
		}
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		refresh();
	}

	override function destroy()
	{
		arrowTargets = null;
		arrowCamera = null;
		owner = null;
		if (instance == this)
			instance = null;
		super.destroy();
	}
}
