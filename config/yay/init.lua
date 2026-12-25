-- yay >= 13, install at ~/.config/yay/init.lua
local function quote(s)
  return "'" .. tostring(s):gsub("'", "'\\''") .. "'"
end
local function review(event, phase)
  local home = assert(os.getenv('HOME'))
  local path = home .. '/.local/lib/yay-ai/gate.py'
  local command = 'python3 ' .. quote(path) .. ' --phase ' .. phase .. ' ' .. quote(event.data.dir)
  local result, why, code = os.execute(command)
  if result ~= 0 and result ~= true then
    yay.abort('AI supply-chain gate blocked '..event.match..' during '..phase..' review')
  end
end
yay.create_autocmd('AURPreInstall', {desc='Review AUR packaging instructions',callback=function(e) review(e,'pre') end})
yay.create_autocmd('AURPostDownload', {desc='Review downloaded source inputs before build',callback=function(e) review(e,'post') end})
