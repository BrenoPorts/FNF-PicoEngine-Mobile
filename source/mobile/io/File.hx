package mobile.io;

import haxe.io.Bytes;
import openfl.utils.Assets;
import sys.io.FileInput;
import sys.io.FileOutput;

class File
{
	static function fromAssets(path:String):Bool
		return !sys.FileSystem.exists(path) && FileSystem.isAssetFile(path);

	public static function getContent(path:String):String
	{
		if (fromAssets(path))
			return Assets.getText(FileSystem.normalize(path));
		return sys.io.File.getContent(path);
	}

	public static function getBytes(path:String):Bytes
	{
		if (fromAssets(path))
			return Assets.getBytes(FileSystem.normalize(path));
		return sys.io.File.getBytes(path);
	}

	public static function saveContent(path:String, content:String):Void
		sys.io.File.saveContent(path, content);

	public static function saveBytes(path:String, bytes:Bytes):Void
		sys.io.File.saveBytes(path, bytes);

	public static function read(path:String, binary:Bool = true):FileInput
		return sys.io.File.read(path, binary);

	public static function write(path:String, binary:Bool = true):FileOutput
		return sys.io.File.write(path, binary);

	public static function append(path:String, binary:Bool = true):FileOutput
		return sys.io.File.append(path, binary);

	public static function update(path:String, binary:Bool = true):FileOutput
		return sys.io.File.update(path, binary);

	public static function copy(srcPath:String, dstPath:String):Void
	{
		if (fromAssets(srcPath))
			sys.io.File.saveBytes(dstPath, getBytes(srcPath));
		else
			sys.io.File.copy(srcPath, dstPath);
	}
}
