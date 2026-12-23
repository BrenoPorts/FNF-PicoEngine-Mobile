package mobile;

import haxe.io.Bytes;
import haxe.io.Path;
import lime.system.System;
import openfl.utils.Assets;
import sys.FileSystem;
import sys.io.File;
#if android
import androidmanager.content.Context;
import androidmanager.content.FileManager;
#end

class StorageUtil
{
	public static final CONTENT_FOLDER:String = "content/";
	public static final MODS_FOLDER:String = "content/mods";
	public static final EXPORTS_FOLDER:String = "content/exports";
	public static final PROVIDER_SUFFIX:String = ".docprovider";

	public static var currentPath(default, null):String;

	static function findStoragePath():String{
		var path:Null<String> = null;
		#if android
		path = Context.getExternalFilesDir();
		if(!isUsable(path)){
			path = Context.getFilesDir();
		}
		#elseif ios
		path = System.documentsDirectory;
		#end
		if(path == null || path.length == 0){
			path = System.applicationStorageDirectory;
		}
		return Path.addTrailingSlash(path);
	}

	static function isUsable(path:Null<String>):Bool{
		if(path == null || path.length == 0){
			return false;
		}
		try{
			createFolder(path);
			return FileSystem.isDirectory(path);
		}
		catch(e){
			return false;
		}
	}

	static function createFolder(path:String):Void{
		if(path != null && path.length > 0 && !FileSystem.exists(path)){
			FileSystem.createDirectory(path);
		}
	}

	public static function init():Void{
		currentPath = findStoragePath();
		try{
			createFolder(currentPath);
			Sys.setCwd(currentPath);
			createFolder(MODS_FOLDER);
		}
		catch(e){}
		extractMods();
	}

	public static function openDataFolder():Bool{
		#if android
		try{
			var packageName:String = openfl.Lib.application.meta.get("packageName");
			if(packageName == null || packageName.length == 0){
				return false;
			}
			var root:String = "content://" + packageName + PROVIDER_SUFFIX + "/root/";
			return FileManager.openUri(root, "vnd.android.document/directory") || FileManager.openUri(root, "vnd.android.document/root");
		}
		catch(e){
			return false;
		}
		#else
		return false;
		#end
	}

	static function extractMods():Void{
		for(id in Assets.list()){
			if(!StringTools.startsWith(id, CONTENT_FOLDER)){
				continue;
			}
			try{
				if(FileSystem.exists(id)){
					continue;
				}
				var bytes:Bytes = Assets.getBytes(id);
				if(bytes == null){
					continue;
				}
				createFolder(Path.directory(id));
				File.saveBytes(id, bytes);
			}
			catch(e){}
		}
	}

	public static function getExportsPath():String{
		createFolder(EXPORTS_FOLDER);
		return EXPORTS_FOLDER;
	}

	public static function exportFile(name:String, content:String):String{
		var path:String = Path.join([getExportsPath(), Path.withoutDirectory(name)]);
		File.saveContent(path, content);
		return path;
	}
}
