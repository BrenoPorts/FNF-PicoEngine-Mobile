package mobile;

import flixel.FlxBasic;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;

class ScreenUtil
{
	static inline var BACKGROUND_COVERAGE:Float = 0.85;

	public static var sideOffset(get, never):Float;
	public static var verticalOffset(get, never):Float;

	static var registered:Bool = false;

	static inline function get_sideOffset():Float
		return Math.max(0, FlxG.width - FlxG.initialWidth) / 2;

	static inline function get_verticalOffset():Float
		return Math.max(0, FlxG.height - FlxG.initialHeight) / 2;

	public static function init():Void
	{
		if (registered)
			return;
		registered = true;
		FlxG.signals.postStateSwitch.add(() -> adaptState(FlxG.state));
		FlxG.signals.gameResized.add((_, _) -> adaptState(FlxG.state));
	}

	public static function adaptState(state:FlxState):Void
	{
		if (state == null || (sideOffset <= 0 && verticalOffset <= 0))
			return;
		if (Std.isOfType(state, funkin.states.PlayState))
			return;
		adaptMembers(state.members);
	}

	public static function adaptMembers(members:Array<FlxBasic>):Void
	{
		if (members == null)
			return;
		for (member in members)
		{
			if (member == null || !member.exists)
				continue;
			if (Std.isOfType(member, FlxSprite) && !Std.isOfType(member, FlxSpriteGroup))
				adaptBackground(cast member);
		}
	}

	static function adaptBackground(sprite:FlxSprite):Void
	{
		if (Std.isOfType(sprite, FlxText) || sprite.graphic == null)
			return;
		var className:String = Type.getClassName(Type.getClass(sprite));
		if (className != null && className.indexOf("Backdrop") != -1)
			return;
		if (sprite.width < FlxG.initialWidth * BACKGROUND_COVERAGE || sprite.height < FlxG.initialHeight * BACKGROUND_COVERAGE)
			return;
		if (sprite.width >= FlxG.width && sprite.height >= FlxG.height)
			return;
		coverSprite(sprite);
	}

	public static function coverSprite(sprite:FlxSprite):Void
	{
		if (sprite == null || sprite.width <= 0 || sprite.height <= 0)
			return;
		var centerX:Float = sprite.x + sprite.width / 2;
		var centerY:Float = sprite.y + sprite.height / 2;
		if (Math.abs(centerX - FlxG.initialWidth / 2) < Math.abs(centerX - FlxG.width / 2))
			centerX += sideOffset;
		if (Math.abs(centerY - FlxG.initialHeight / 2) < Math.abs(centerY - FlxG.height / 2))
			centerY += verticalOffset;
		var needed:Float = Math.max(FlxG.width / sprite.width, FlxG.height / sprite.height);
		if (needed > 1)
		{
			sprite.scale.x *= needed;
			sprite.scale.y *= needed;
			sprite.updateHitbox();
		}
		sprite.setPosition(centerX - sprite.width / 2, centerY - sprite.height / 2);
	}

	public static function coverScroll(sprite:FlxSprite, scrollY:Float):Void
	{
		if (sprite == null || sprite.width <= 0 || sprite.height <= 0)
			return;
		var needed:Float = Math.max(FlxG.width / sprite.width, FlxG.height * (1 + scrollY) / sprite.height);
		if (needed > 1)
		{
			sprite.scale.x *= needed;
			sprite.scale.y *= needed;
			sprite.updateHitbox();
		}
		sprite.screenCenter();
	}

	public static function centerGroup(group:FlxTypedGroup<Dynamic>):Void
	{
		if (group == null)
			return;
		for (member in group.members)
		{
			if (member == null)
				continue;
			var object:flixel.FlxObject = cast member;
			object.x += sideOffset;
			object.y += verticalOffset;
		}
	}
}
