package funkin.game.modchart.modifiers;

typedef DrawnPoint = {
	var dist:Float;
	var x:Float;
	var y:Float;
	var z:Float;
}

/**
 * Ill explain this modifier as it does look weird
 * Basically, this modifier allows you to define a path for notes to follow
 * based on points you place either in the editor (If I manage to add it) or through HScript
 * 
 * Also, temporal name, im not sure if "DrawnPath" is the best name for this. Maybe something like "PointPath"? Nah I dont know
 */
class DrawnPathModifier extends NoteModifier {
	static final STEP:Float = 4;

	static var points:Map<String, Array<DrawnPoint>> = [];
	static var tables:Map<String, Array<Float>> = [];

	override function getName() return 'drawnPath';
	override function getOrder() return Modifier.ModifierOrder.LAST;

	/**
	 * Give it an array of points and it will draw the path for the notes of the receptor you choose
	 * @param player The PlayField's player index
	 * @param column The receptor of the PlayField
	 * @param list The list of points the path will follow
	 */
	public static function setPoints(player:Int, column:Int, list:Array<DrawnPoint>){
		var key:String = player + ':' + column;
		var sorted:Array<DrawnPoint> = list.copy();
		sorted.sort((a, b) -> a.dist < b.dist ? -1 : (a.dist > b.dist ? 1 : 0));
		points.set(key, sorted);
		tables.set(key, buildTable(sorted));
	}

	/**
	 * Give it an array of points and it will draw the path for all the receptors of the PlayField you choose
	 * @param player The PlayField's player index
	 * @param columns Number of receptors the PlayField has (I could technically just do myField.keyCount)
	 * @param list The list of points the path will follow
	 */
	public static function setAllColumns(player:Int, columns:Int, list:Array<DrawnPoint>){
		for (column in 0...columns) setPoints(player, column, list);
	}

	/**
	 * Get the points of a receptor of a PlayField
	 * @param player The PlayField's player index
	 * @param column The receptor of the PlayField
	 * @return The list of points the path of that strum follows
	 */
	public static function getPoints(player:Int, column:Int){
		var list:Array<DrawnPoint> = points.get(player + ':' + column);
		return list == null ? [] : list;
	}

	public static function clear(){
		points.clear();
		tables.clear();
	}

	static function buildTable(list:Array<DrawnPoint>){
		var table:Array<Float> = [];
		if(list.length == 0) return table;

		var all:Array<DrawnPoint> = [{dist: 0, x: 0, y: 0, z: 0}];
		for(point in list)
			if(point.dist > 0) all.push(point);

		var last:Float = all[all.length - 1].dist;
		var count:Int = Math.ceil(last / STEP) + 1;
		var segment:Int = 0;

		for(i in 0...count){
			var dist:Float = i * STEP;
			while (segment < all.length - 2 && dist > all[segment + 1].dist) segment++;

			if(all.length < 2 || dist >= last){
				var end:DrawnPoint = all[all.length - 1];
				table.push(end.x);
				table.push(end.y);
				table.push(end.z);
				continue;
			}

			var p1:DrawnPoint = all[segment];
			var p2:DrawnPoint = all[segment + 1];
			var p0:DrawnPoint = segment > 0 ? all[segment - 1] : p1;
			var p3:DrawnPoint = segment + 2 < all.length ? all[segment + 2] : p2;
			var span:Float = p2.dist - p1.dist;
			var t:Float = span > 0 ? (dist - p1.dist) / span : 0;

			table.push(curve(p0.x, p1.x, p2.x, p3.x, t));
			table.push(curve(p0.y, p1.y, p2.y, p3.y, t));
			table.push(curve(p0.z, p1.z, p2.z, p3.z, t));
		}
		return table;
	}

	// Really good stolen code from uh... Somewhere... Its not in my search history for some reason so uh... Thanks, whoever made this
	// I know now what a Catmull-Rom spline is
	static inline function curve(a:Float, b:Float, c:Float, d:Float, t:Float):Float {
		var t2:Float = t * t;
		var t3:Float = t2 * t;
		return 0.5 * ((2 * b) + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (-a + 3 * b - 3 * c + d) * t3);
	}

	override function getPos(time:Float, visualDiff:Float, timeDiff:Float, beat:Float, pos:DrawInstruction, data:Int, player:Int, obj:FlxSprite){
		var amount:Float = getValue(player);
		if (amount == 0 || visualDiff <= 0) return pos;

		var field:PlayField = PlayField.fields[player];
		var column:Int = field != null && field.keyCount > 0 ? data % field.keyCount : data;
		var table:Array<Float> = tables.get(player + ':' + column);
		if(table == null || table.length == 0) return pos;

		var last:Int = Std.int(table.length / 3) - 1;
		var position:Float = visualDiff / STEP;
		var index:Int = Std.int(position);

		var x:Float;
		var y:Float;
		var z:Float;
		if(index >= last){
			x = table[last * 3];
			y = table[last * 3 + 1];
			z = table[last * 3 + 2];
		} else {
			var t:Float = position - index;
			var a:Int = index * 3;
			var b:Int = a + 3;
			x = table[a] + (table[b] - table[a]) * t;
			y = table[a + 1] + (table[b + 1] - table[a + 1]) * t;
			z = table[a + 2] + (table[b + 2] - table[a + 2]) * t;
		}

		pos.x += x * amount;
		pos.y += y * amount;
		pos.z += z * amount;
		return pos;
	}
}