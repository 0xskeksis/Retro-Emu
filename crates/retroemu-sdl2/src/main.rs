use sdl2::event::{Event, WindowEvent};
use sdl2::keyboard::Keycode;
use sdl2::pixels::Color;

const LCD_WIDTH: u32 = 160;
const LCD_HEIGHT: u32 = 144;
const SCALE: u32 = 4;

fn main() -> Result<(), String> {
    let sdl = sdl2::init()?;
    let video = sdl.video()?;

    let window = video
        .window("RetroEmu", LCD_WIDTH * SCALE, LCD_HEIGHT * SCALE)
        .position_centered()
        .resizable()
        .build()
        .map_err(|e| e.to_string())?;
    let mut canvas = window.into_canvas().build().map_err(|e| e.to_string())?;
    let mut events = sdl.event_pump()?;

    redraw(&mut canvas);

    'running: loop {
        match events.wait_event() {
            Event::Quit { .. } | Event::KeyDown { keycode: Some(Keycode::Escape), .. } => break 'running,
            Event::Window { win_event: WindowEvent::Exposed | WindowEvent::SizeChanged(..), .. } => {
                redraw(&mut canvas)
            }
            _ => {}
        }
    }
    Ok(())
}

fn redraw(canvas: &mut sdl2::render::WindowCanvas) {
    canvas.set_draw_color(Color::RGB(0, 0, 0));
    canvas.clear();
    canvas.present();
}
