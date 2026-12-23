package mobile.io;

import openfl.utils.Assets;
import sys.FileStat;
import sys.thread.Mutex;

class FileSystem
{
	static var files:Map<String, Bool>;
	static var directories:Map<String, Map<String, Bool>>;
	static var mutex:Mutex = new Mutex();

	public static function normalize(path:String):String
	{
		if (path == null)
			return '';
		path = path.replace('\\', '/');
		while (path.startsWith('./'))
			path = path.substr(2);
		while (path.contains('//'))
			path = path.replace('//', '/');
		while (path.length > 1 && path.endsWith('/'))
			path = path.substr(0, path.length - 1);
		if (path == '.' || path == '/')
			return '';
		return path;
	}

	public static function buildIndex():Void
	{
		if (files != null)
			return;

		mutex.acquire();
		if (files == null)
		{
			var builtFiles:Map<String, Bool> = new Map<String, Bool>();
			var builtDirectories:Map<String, Map<String, Bool>> = new Map<String, Map<String, Bool>>();
			for (id in Assets.list())
			{
				var asset:String = normalize(id);
				if (asset.startsWith('content/'))
					continue;
				builtFiles.set(asset, true);
				var parent:String = '';
				for (part in asset.split('/'))
				{
					var children:Map<String, Bool> = builtDirectories.get(parent);
					if (children == null)
					{
						children = new Map<String, Bool>();
						builtDirectories.set(parent, children);
					}
					children.set(part, true);
					parent = parent.length == 0 ? part : parent + '/' + part;
				}
			}
			directories = builtDirectories;
			files = builtFiles;
		}
		mutex.release();
	}

	public static function assetExists(path:String):Bool
	{
		buildIndex();
		var key:String = normalize(path);
		return key.length > 0 && (files.exists(key) || directories.exists(key));
	}

	public static function isAssetFile(path:String):Bool
	{
		buildIndex();
		return files.exists(normalize(path));
	}

	public static function isAssetDirectory(path:String):Bool
	{
		buildIndex();
		var key:String = normalize(path);
		return key.length > 0 && directories.exists(key);
	}

	public static function nativePath(path:String):String
	{
		if (path == null || path.startsWith('/'))
			return path;
		return haxe.io.Path.join([Sys.getCwd(), normalize(path)]);
	}

	public static function exists(path:String):Bool
	{
		return sys.FileSystem.exists(path) || assetExists(path);
	}

	public static function isDirectory(path:String):Bool
	{
		if (sys.FileSystem.exists(path))
			return sys.FileSystem.isDirectory(path);
		return isAssetDirectory(path);
	}

	public static function readDirectory(path:String):Array<String>
	{
		var result:Array<String> = [];
		if (sys.FileSystem.exists(path) && sys.FileSystem.isDirectory(path))
			result = sys.FileSystem.readDirectory(path);

		buildIndex();
		var children:Map<String, Bool> = directories.get(normalize(path));
		if (children != null)
			for (child in children.keys())
				if (!result.contains(child))
					result.push(child);

		if (result.length == 0 && !exists(path))
			return sys.FileSystem.readDirectory(path);
		return result;
	}

	public static function stat(path:String):FileStat
		return sys.FileSystem.stat(path);

	public static function rename(path:String, newPath:String):Void
		sys.FileSystem.rename(path, newPath);

	public static function fullPath(relPath:String):String
		return sys.FileSystem.fullPath(relPath);

	public static function absolutePath(relPath:String):String
		return sys.FileSystem.absolutePath(relPath);

	public static function createDirectory(path:String):Void
		sys.FileSystem.createDirectory(path);

	public static function deleteFile(path:String):Void
		sys.FileSystem.deleteFile(path);

	public static function deleteDirectory(path:String):Void
		sys.FileSystem.deleteDirectory(path);
}
