package funkin.states.options.data;

#if mobile
import mobile.Haptics;

class MobileOptionsSubState extends BaseOptionsMenu
{
	public function new()
	{
		title = Language.getPhrase('mobile_menu', 'Mobile Options');
		rpcTitle = 'Mobile Options Menu';

		var option:Option = new Option('Haptics',
			'Change,\nwhich actions make the device vibrate.',
			'hapticsMode',
			STRING,
			Haptics.MODES);
		option.onChange = Haptics.preview;
		addOption(option);

		var option:Option = new Option('Haptics Intensity',
			'Change,\nhow strong the vibration is.',
			'hapticsIntensity',
			FLOAT);
		option.displayFormat = '%vx';
		option.scrollSpeed = 2;
		option.minValue = Haptics.MIN_INTENSITY;
		option.maxValue = Haptics.MAX_INTENSITY;
		option.changeValue = 0.1;
		option.decimals = 1;
		option.onChange = Haptics.preview;
		addOption(option);

		super();
	}
}
#end
