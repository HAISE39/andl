require "import"
import "android.app.*"
import "android.os.*"
import "android.widget.*"
import "android.view.*"
import "floating"
import "akg.alphe.particle.ParticlesView"
import "layout"
import "floating"
import "icon"
import "android.provider.Settings"
import "android.content.Context"
import "android.graphics.Typeface"
import "android.graphics.drawable.ColorDrawable"
import "android.content.*"
import "android.graphics.*"
import "android.net.*"
import "java.io.File"
import "java.io.FileOutputStream"
import "java.io.ByteArrayOutputStream"
import "zip4j"

os.execute("su")

local bf=File(activity.getLuaDir().."/res/biyot.ttf")
local mf=File(activity.getLuaDir().."/res/Monster.ttf")
local sns=File(activity.getLuaDir().."/res/sans.ttf")
local tf=Typeface.createFromFile(bf)
local tf2=Typeface.createFromFile(mf)
local tf3=Typeface.createFromFile(sns)


local pkg = "com.blackpanther.ninjaarashi2" -- Game Package

-- Resize functionality variables
local isResizing = false
local startTouchX, startTouchY = 0, 0
local startWidth, startHeight = 0, 0
local minWidth = 50 -- %w - min percentage of screen width
local maxWidth = 90 -- %w - max percentage of screen width

-- Function to create resize indicator icon if it doesn't exist
function createResizeIcon()
  local iconPath = activity.getLuaDir().."/res/resize.png"
  local file = File(iconPath)

  if not file.exists() then
    -- Create resize icon programmatically
    local bitmap = Bitmap.createBitmap(48, 48, Bitmap.Config.ARGB_8888)
    local canvas = Canvas(bitmap)
    local paint = Paint()
    paint.setAntiAlias(true)
    paint.setColor(0xFFFFFFFF) -- White color
    paint.setStrokeWidth(4)

    -- Draw resize icon (bottom-right corner style)
    canvas.drawLine(24, 48, 48, 24, paint)
    canvas.drawLine(32, 48, 48, 32, paint)
    canvas.drawLine(40, 48, 48, 40, paint)

    -- Save bitmap using ByteArrayOutputStream
    local bos = ByteArrayOutputStream()
    bitmap.compress(Bitmap.CompressFormat.PNG, 100, bos)

    -- Write bytes to file
    local fos = FileOutputStream(file)
    fos.write(bos.toByteArray())
    fos.flush()
    fos.close()
    bos.close()
  end
end

-- Get screen width in pixels
function getScreenWidth()
  return activity.getResources().getDisplayMetrics().widthPixels
end

-- Get screen height in pixels
function getScreenHeight()
  return activity.getResources().getDisplayMetrics().heightPixels
end

-- Simplified resize setup
function setupResizeHandle()
  -- Create resize icon if needed
  pcall(createResizeIcon)

  -- Set resize handle listener after a slight delay to ensure UI is ready
  task(500, function()
    if resize_handle then
      resize_handle.setOnTouchListener({
        onTouch = function(view, event)
          local action = event.getAction()

          if action == MotionEvent.ACTION_DOWN then
            -- Start resizing
            isResizing = true
            startTouchX = event.getRawX()
            startTouchY = event.getRawY()
            if win_mainview then
              startWidth = win_mainview.getWidth()
              startHeight = win_mainview.getHeight()
            end
            view.setAlpha(1.0)
            return true

           elseif action == MotionEvent.ACTION_MOVE and isResizing then
            if win_mainview then
              -- Calculate new dimensions
              local dx = event.getRawX() - startTouchX
              local dy = event.getRawY() - startTouchY

              local newWidth = startWidth + dx
              local newHeight = startHeight + dy

              -- Constrain width to screen bounds
              local screenWidth = getScreenWidth()
              local pctWidth = (newWidth / screenWidth) * 100
              if pctWidth < minWidth then
                newWidth = screenWidth * minWidth / 100
               elseif pctWidth > maxWidth then
                newWidth = screenWidth * maxWidth / 100
              end

              -- Update layout parameters
              local params = win_mainview.getLayoutParams()
              params.width = newWidth
              params.height = newHeight
              win_mainview.setLayoutParams(params)
            end

            return true

           elseif action == MotionEvent.ACTION_UP or action == MotionEvent.ACTION_CANCEL then
            -- End resizing
            isResizing = false
            view.setAlpha(0.8)
            return true
          end

          return false
        end
      })
    end
  end)
end

-- Apply activity settings
activity.getWindow().addFlags(WindowManager.LayoutParams.FLAG_TRANSLUCENT_STATUS)
activity.overridePendingTransition(android.R.anim.fade_in, android.R.anim.fade_out)
activity.setContentView(loadlayout(layout))
activity.setTheme(R.AndLua1)

-- Setup resize handling
setupResizeHandle()

-- Custom toast layout
cstmToast={
  CardView;
  layout_width="wrap_content";
  backgroundColor="0xCC333333";
  radius="10dp";
  padding="10dp";
  CardElevation="9dp";
  {
    LinearLayout;
    padding="8dp";
    gravity="center";
    {
      ImageView;
      src="icon.png";
      layout_width="10%w";
      layout_marginRight="2%w";
      layout_height="3%h";
    };
    {
      TextView;
      id="msg";
      text=tttxt;
      textColor="0xFF0088FF";
      textSize="16sp";
    };
  };
};

function SansFont(ido,file)
  ido.setTypeface(Typeface.createFromFile(File(file)))
end

function MyToast(tttxt)
  toast=Toast.makeText(activity,tttxt,Toast.LENGTH_SHORT)
  .setView(loadlayout(cstmToast))
  .show()
  SansFont(msg,activity.getLuaDir().."/res/sans.ttf")
  msg.setText(tttxt)
end

function checkRootAccess()
  local p = io.popen("su -c 'id -u'", "r")
  local result = ""
  if p then
    result = p:read("*a")
    p:close()
  end
  return result:match("0")
end

function requestRootAccess()
  local p = io.popen("su -c 'echo root_granted'", "r")
  local result = ""
  if p then
    result = p:read("*a")
    p:close()
  end
  return result:match("root_granted")
end

function updateRootStatus()
  if checkRootAccess() then
    asp.setText("Root : Granted")
    asp.setTextColor(0xFF00FF00)
    asp.setTypeface(tf3);
   else
    asp.setText("Root : Not Found")
    asp.setTextColor(0xFFFF0000)
  end
end

updateRootStatus()

function tryGetRoot()
  if requestRootAccess() then
    asp.setText("Root : Granted")
    asp.setTypeface(tf3);
    asp.setTextColor(0xFF00FF00)
    return true
   else
    asp.setText("Root : Not Found")
    asp.setTextColor(0xFFFF0000)
    return false
  end
end

thread(function()
  while true do
    activity.runOnUiThread(updateRootStatus)
    Thread.sleep(2000)
  end
end)

-- Intro music
import("android.media.MediaPlayer")
mediaPlayer = MediaPlayer()
mediaPlayer.reset()
mediaPlayer.setDataSource(activity.getLuaDir() .. "/Music/intro.mp3")
mediaPlayer.prepare()
mediaPlayer.setOnPreparedListener(MediaPlayer.OnPreparedListener({
  onPrepared = function(mp)
    mediaPlayer.start()
  end
}))

-- Stop mediaPlayer when leaving the injector interface
function onPause()
  if mediaPlayer ~= nil and mediaPlayer.isPlaying() then
    mediaPlayer.pause()
  end
end

-- Resume mediaPlayer when returning to the injector interface
function onResume()
  if mediaPlayer ~= nil and not mediaPlayer.isPlaying() then
    mediaPlayer.start()
  end
end

-- Stop mediaPlayer only when the injector is fully closed
function onDestroy()
  if isFinishing() then
    if mediaPlayer ~= nil then
      mediaPlayer.stop()
      mediaPlayer.release()
      mediaPlayer = nil
    end
  end
end

function Refresh()
  require("import")
  while true do
    Thread.sleep(100)
    call("time")
  end
end
thread(Refresh){}

function Waterdropanimation(Controls,time)
  import "android.animation.ObjectAnimator"
  ObjectAnimator().ofFloat(Controls,"scaleX",{1,.8,1.3,.9,1}).setDuration(time).start()
  ObjectAnimator().ofFloat(Controls,"scaleY",{1,.8,1.3,.9,1}).setDuration(time).start()
end

function CircleButton(view,InsideColor,radiu,InsideColor1)
  import "android.graphics.drawable.GradientDrawable"
  drawable = GradientDrawable()
  drawable.setShape(GradientDrawable.RECTANGLE)
  drawable.setCornerRadii({radiu, radiu, radiu, radiu, radiu, radiu, radiu, radiu})
  drawable.setColor(InsideColor)
  drawable.setStroke(2, InsideColor1)
  view.setBackgroundDrawable(drawable)
end

if Settings.canDrawOverlays(activity) then else intent=Intent("android.settings.action.MANAGE_OVERLAY_PERMISSION");
  intent.setData(Uri.parse("package:" .. this.getPackageName())); this.startActivity(intent);
end

-- Main window setup
LayoutVIP=activity.getSystemService(Context.WINDOW_SERVICE)
HasFocus=false
WmHz =WindowManager.LayoutParams()
if Build.VERSION.SDK_INT >= 26 then WmHz.type =WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
 else WmHz.type =WindowManager.LayoutParams.TYPE_SYSTEM_ALERT
end
import "android.graphics.PixelFormat"
WmHz.format =PixelFormat.RGBA_8888
WmHz.x = 0
WmHz.y = 0
WmHz.flags=WindowManager.LayoutParams().FLAG_NOT_FOCUSABLE
WmHz.gravity = Gravity.LEFT | Gravity.TOP
WmHz.width = WindowManager.LayoutParams.WRAP_CONTENT
WmHz.height = WindowManager.LayoutParams.WRAP_CONTENT
mainWindow = loadlayout(floating)
isMax=false

-- Icon window setup
LayoutVIP1=activity.getSystemService(Context.WINDOW_SERVICE)
HasFocus=false
WmHz1 =WindowManager.LayoutParams()
if Build.VERSION.SDK_INT >= 26 then WmHz1.type =WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
 else WmHz1.type =WindowManager.LayoutParams.TYPE_SYSTEM_ALERT
end
WmHz1.format =PixelFormat.RGBA_8888
WmHz1.x = 0
WmHz1.y = 0
WmHz1.flags=WindowManager.LayoutParams().FLAG_NOT_FOCUSABLE
WmHz1.gravity = Gravity.LEFT | Gravity.TOP
WmHz1.width = WindowManager.LayoutParams.WRAP_CONTENT
WmHz1.height = WindowManager.LayoutParams.WRAP_CONTENT
minWindow = loadlayout(icon)
OpenM=false

AimPov=activity.getSystemService(Context.WINDOW_SERVICE)
HasFocus=false
WmHzA = WindowManager.LayoutParams()
if Build.VERSION.SDK_INT >= 26 then
  WmHzA.type = WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
 else
  WmHzA.type = WindowManager.LayoutParams.TYPE_SYSTEM_ALERT
end
WmHzA.format = PixelFormat.RGBA_8888
WmHzA.flags = WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE |
WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE |
WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL

-- Window movement handler
function win_move.OnTouchListener(v,event)
  if isResizing then return false end -- Don't move window during resize

  if event.getAction()==MotionEvent.ACTION_DOWN then
    firstX=event.getRawX()
    firstY=event.getRawY()
    wmX=WmHz.x
    wmY=WmHz.y
    return true

   elseif event.getAction()==MotionEvent.ACTION_MOVE then
    local newX = wmX+(event.getRawX()-firstX)
    local newY = wmY+(event.getRawY()-firstY)

    -- Edge snapping (to screen edges)
    local screenWidth = getScreenWidth()
    local screenHeight = getScreenHeight()
    local windowWidth = mainWindow.getWidth()
    local windowHeight = mainWindow.getHeight()
    local snapDistance = 30 -- pixels

    -- Snap to left edge
    if newX < snapDistance then
      newX = 0
    end

    -- Snap to right edge
    if newX > screenWidth - windowWidth - snapDistance then
      newX = screenWidth - windowWidth
    end

    -- Snap to top edge
    if newY < snapDistance then
      newY = 0
    end

    -- Snap to bottom edge
    if newY > screenHeight - windowHeight - snapDistance then
      newY = screenHeight - windowHeight
    end

    WmHz.x = newX
    WmHz.y = newY
    LayoutVIP.updateViewLayout(mainWindow,WmHz)
    return true
  end
  return true
end

function Win_minWindow.OnTouchListener(v,event)
  if event.getAction()==MotionEvent.ACTION_DOWN then
    firstX=event.getRawX()
    firstY=event.getRawY()
    wmX=WmHz1.x
    wmY=WmHz1.y
   elseif event.getAction()==MotionEvent.ACTION_MOVE then
    WmHz1.x=wmX+(event.getRawX()-firstX)
    WmHz1.y=wmY+(event.getRawY()-firstY)
    LayoutVIP1.updateViewLayout(minWindow,WmHz1)
   elseif event.getAction()==MotionEvent.ACTION_UP then
   else
  end return false end

function Win_minWindow.onClick(v)
  Waterdropanimation(Win_minWindow,50)
  if OpenM==false then
    OpenM=true
    LayoutVIP.addView(mainWindow,WmHz)
   else
    if OpenM==true then
      OpenM=false
      LayoutVIP.removeView(mainWindow)
    end
  end
end

function Win_minWindow.onLongClick(v)
  if isMax==true && OpenM==true then
    isMax=false OpenM=false
    LayoutVIP.removeView(mainWindow)
    LayoutVIP1.removeView(minWindow)
    vibrator = activity.getSystemService(Context.VIBRATOR_SERVICE)
    vibrator.vibrate( long{650,650} ,-1)
    MyToast("Killed")
  end
end

function start.onClick()
  vibrator = activity.getSystemService(Context.VIBRATOR_SERVICE)
  vibrator.vibrate( long{650,650} ,-1)
  Waterdropanimation(start,50)
  if isMax==false then
    isMax=true
    LayoutVIP1.addView(minWindow,WmHz1)
    xmenu1.setVisibility(View.VISIBLE)
    MyToast("Opend")
  end
end

function stop.onClick()
  Waterdropanimation(stop,50)
  if isMax==true && OpenM==true then
    isMax=false OpenM=false
    xmenu1.setVisibility(View.GONE)
    LayoutVIP.removeView(mainWindow)
    LayoutVIP1.removeView(minWindow)

    -- Also remove FOV overlay if it's active
    if fovchbx and fovchbx.Checked then
      AimPov.removeView(minWindowAP)
      fovchbx.Checked = false
    end

   elseif isMax==true && OpenM==false then
    isMax=false
    xmenu1.setVisibility(View.GONE)
    LayoutVIP1.removeView(minWindow)

    -- Also remove FOV overlay if it's active
    if fovchbx and fovchbx.Checked then
      AimPov.removeView(minWindowAP)
      fovchbx.Checked = false
    end
    MyToast("Closed")
  end
end

CircleButton(win_mainview,0x80000000, 40, 0xFFFFFFFF)
CircleButton(Win_minWindow,0xFF151A20 ,1000, 0xFFFFFFFF)
CircleButton(start, 0x00000000, 40, 0xFFFFFFFF)
CircleButton(stop, 0x00000000, 40, 0xFFFFFFFF)
CircleButton(game, 0x00000000, 40, 0xFFFFFFFF)
CircleButton(telegram, 0x00000000, 40, 0xFFFFFFFF)
CircleButton(clearlogs, 0x00000000, 40, 0xFFFFFFFF)
CircleButton(guest, 0x00000000, 40, 0xFFFFFFFF)

start.getPaint().setFakeBoldText(true)
stop.getPaint().setFakeBoldText(true)
clearlogs.getPaint().setFakeBoldText(true)
guest.getPaint().setFakeBoldText(true)
ttl1.setTypeface(Typeface.MONOSPACE)
t1.getPaint().setFakeBoldText(true)

game.getPaint().setFakeBoldText(true)
telegram.getPaint().setFakeBoldText(true)
asp.getPaint().setFakeBoldText(true)
asp1.getPaint().setFakeBoldText(true)

function telegram.onClick()
  Waterdropanimation(telegram,80)
  activity.startActivity(Intent("android.intent.action.VIEW",Uri.parse("https://t.me/CheatCodeRevo")))
end -- Add you telegram channel link here

function clearlogs.onClick()
  Waterdropanimation(clearlogs,80)
  os.exit()
end

function guest.onClick()
  Waterdropanimation(guest,80)
  url = "https://youtube.com/@cheatcode-revolution"
  activity.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
end -- Add your Youtube channel link here

import "com.tencent.qq.widget.*"

------Game Run Coding-------

function game.onClick()
  Waterdropanimation(startgame,150)
  this.startActivity(activity.getPackageManager().getLaunchIntentForPackage(pkg));
end

------Injector Expire Code-------
-- This is for Expire our Injector in specific time
Date = "20250615" -- Enter your date (In Format YYYYMMDD)
date = os.date("%Y%m%d")

-- Calculate remaining days until expiration in a simpler way
local function getRemainingDays()
  local currentYear = tonumber(string.sub(date, 1, 4))
  local currentMonth = tonumber(string.sub(date, 5, 6))
  local currentDay = tonumber(string.sub(date, 7, 8))

  local expYear = tonumber(string.sub(Date, 1, 4))
  local expMonth = tonumber(string.sub(Date, 5, 6))
  local expDay = tonumber(string.sub(Date, 7, 8))

  local yearDiff = expYear - currentYear
  local monthDiff = expMonth - currentMonth
  local dayDiff = expDay - currentDay

  -- Total days remaining (approximate)
  local totalDays = yearDiff * 365 + monthDiff * 30 + dayDiff

  if totalDays < 0 then
    return "EXPIRED"
   else
    return totalDays .. " days"
  end
end

if date >= Date then
  vibrator = activity.getSystemService(Context.VIBRATOR_SERVICE)
  vibrator.vibrate({650, 650}, -1)

  dialog = AlertDialog.Builder(this)
  .setTitle("⚠️ Expired Alert ⚠️")
  .setCancelable(false)
  .setMessage("Update is required.\n\nPlease contact support to resolve this issue:\n\nClick Join to access the support group.")
  .setPositiveButton("Exit", {onClick=function(v)
      os.exit()
    end})
  .setNeutralButton("Join", {onClick=function(v)
      url = "https://t.me/BadLuck_69" -- By using this link user can reach you whenever your injector expired.
      -- So use your profile link
      activity.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
      os.exit()
    end})
  .show()

  dialog.getWindow().setBackgroundDrawableResource(android.R.color.background_light)

  import "android.text.SpannableString"
  import "android.text.style.ForegroundColorSpan"
  import "android.text.Spannable"

  local texttitle = SpannableString("⚠️ Expired Alert ⚠️")
  texttitle.setSpan(ForegroundColorSpan(0xFFFF0000), 0, #texttitle, Spannable.SPAN_EXCLUSIVE_INCLUSIVE)
  dialog.setTitle(texttitle)

  local textView = dialog.findViewById(android.R.id.message)
  if textView then
    textView.setTextColor(0xFF000000)
  end

  local positiveButton = dialog.getButton(DialogInterface.BUTTON_POSITIVE)
  if positiveButton then
    positiveButton.setTextColor(0xFFFF0000)
  end

  local neutralButton = dialog.getButton(DialogInterface.BUTTON_NEUTRAL)
  if neutralButton then
    neutralButton.setTextColor(0xFF2196F3)
  end

  return
 else
  -- Set the remaining time text when not expired
  local remainingDays = getRemainingDays()
  asp1.setText("Days Left : " .. remainingDays)
  asp1.setTypeface(tf3);
end

t1.setTypeface(tf2);
TitleQ.setTypeface(tf);

function exec(cmd)
  local p=io.popen(string.format('%s',cmd))
  local s=p:read("*a")
  p:close()
  return s
end

function EXE(shScript, MRDmod)
  local dir = activity.getLuaDir() .. "/" .. shScript
  import "com.androlua.util.RootUtil"
  local root = RootUtil()

  local isShellScript = string.match(shScript:lower(), "%.sh$")

  if root.haveRoot() == true then
    os.execute("su -c chmod 777 " .. dir)
    if isShellScript then
      Runtime.getRuntime().exec("su -c sh " .. dir)
     else
      Runtime.getRuntime().exec("su -c " .. dir)
    end
   else
    os.execute("chmod 777 " .. dir)
    if isShellScript then
      Runtime.getRuntime().exec("sh " .. dir)
     else
      Runtime.getRuntime().exec(dir)
    end
  end
  Toast.makeText(activity, MRDmod, Toast.LENGTH_SHORT).show()
end


function Toggle1.OnCheckedChangeListener()
  if Toggle1.checked then
    EXE("cpp/NoCoolDown.sh", "Active")
  end
end

