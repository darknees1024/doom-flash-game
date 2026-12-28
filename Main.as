package {
    import flash.display.Sprite;
    import flash.display.Bitmap;
    import flash.display.BitmapData;
    import flash.events.Event;
    import flash.events.KeyboardEvent;
    import flash.ui.Keyboard;

    public class Main extends Sprite {

        private const W:int = 160;
        private const H:int = 100;

        private var pixels:BitmapData;
        private var keys:Object = {};

        private var px:Number = 3.5;
        private var py:Number = 3.5;
        private var angle:Number = 0;

        private var world:Array = [
            "11111111",
            "10000001",
            "10110001",
            "10000001",
            "10011001",
            "10000001",
            "10000001",
            "11111111"
        ];

        public function Main() {
            pixels = new BitmapData(W, H, false, 0);
            var screen:Bitmap = new Bitmap(pixels);
            screen.scaleX = 4;
            screen.scaleY = 4;
            screen.smoothing = false;
            addChild(screen);

            if (stage) startGame();
            else addEventListener(Event.ADDED_TO_STAGE, startGame);
        }

        private function startGame(e:Event = null):void {
            removeEventListener(Event.ADDED_TO_STAGE, startGame);
            stage.frameRate = 30;
            stage.addEventListener(KeyboardEvent.KEY_DOWN, keyDown);
            stage.addEventListener(KeyboardEvent.KEY_UP, keyUp);
            addEventListener(Event.ENTER_FRAME, gameLoop);
        }

        private function keyDown(e:KeyboardEvent):void {
            keys[e.keyCode] = true;
        }

        private function keyUp(e:KeyboardEvent):void {
            keys[e.keyCode] = false;
        }

        private function gameLoop(e:Event):void {
            var move:Number = 0;
            var turn:Number = 0;

            if (keys[Keyboard.W] || keys[Keyboard.UP]) move = 0.08;
            if (keys[Keyboard.S] || keys[Keyboard.DOWN]) move = -0.08;
            if (keys[Keyboard.LEFT]) turn = -0.06;
            if (keys[Keyboard.RIGHT]) turn = 0.06;

            angle += turn;

            var nx:Number = px + Math.cos(angle) * move;
            var ny:Number = py + Math.sin(angle) * move;

            if (!isWall(nx, py)) px = nx;
            if (!isWall(px, ny)) py = ny;

            render();
        }

        private function isWall(x:Number, y:Number):Boolean {
            var mx:int = int(x);
            var my:int = int(y);

            if (mx < 0 || my < 0 || mx >= 8 || my >= 8)
                return true;

            return world[my].charAt(mx) == "1";
        }

        private function render():void {
            for (var x:int = 0; x < W; x++) {

                var camera:Number = 2 * x / W - 1;
                var rayX:Number = Math.cos(angle) - Math.sin(angle) * camera;
                var rayY:Number = Math.sin(angle) + Math.cos(angle) * camera;

                var mapX:int = int(px);
                var mapY:int = int(py);

                var deltaX:Number = Math.abs(1 / rayX);
                var deltaY:Number = Math.abs(1 / rayY);

                var stepX:int;
                var stepY:int;
                var sideX:Number;
                var sideY:Number;

                if (rayX < 0) {
                    stepX = -1;
                    sideX = (px - mapX) * deltaX;
                } else {
                    stepX = 1;
                    sideX = (mapX + 1 - px) * deltaX;
                }

                if (rayY < 0) {
                    stepY = -1;
                    sideY = (py - mapY) * deltaY;
                } else {
                    stepY = 1;
                    sideY = (mapY + 1 - py) * deltaY;
                }

                var hit:Boolean = false;
                var side:int = 0;

                while (!hit) {
                    if (sideX < sideY) {
                        sideX += deltaX;
                        mapX += stepX;
                        side = 0;
                    } else {
                        sideY += deltaY;
                        mapY += stepY;
                        side = 1;
                    }

                    if (world[mapY].charAt(mapX) == "1")
                        hit = true;
                }

                var distance:Number;
                if (side == 0)
                    distance = sideX - deltaX;
                else
                    distance = sideY - deltaY;

                if (distance < 0.1) distance = 0.1;

                var wallHeight:int = int(H / distance);
                var top:int = int((H - wallHeight) / 2);
                var bottom:int = top + wallHeight;

                for (var y:int = 0; y < H; y++) {
                    var color:uint;

                    if (y < top) {
                        color = 0x303044;
                    } else if (y > bottom) {
                        color = 0x242020;
                    } else {
                        var shade:Number = 1 / (1 + distance * 0.18);
                        var red:int = int(125 * shade);
                        var green:int = int(45 * shade);
                        var blue:int = int(35 * shade);

                        if (side == 1) {
                            red *= 0.7;
                            green *= 0.7;
                            blue *= 0.7;
                        }

                        color = (red << 16) | (green << 8) | blue;
                    }

                    pixels.setPixel(x, y, color);
                }
            }
        }
    }
}
