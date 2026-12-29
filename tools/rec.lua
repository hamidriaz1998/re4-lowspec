-- Records every frame's time. LAB.stats(label) prints average, and the slowest 1% and 5%.
LAB.t, LAB.recording = {}, false
if not LAB.rec_hooked then LAB.rec_hooked = true
  re.on_frame(function() local now = os.clock() if LAB.recording and LAB.last then LAB.t[#LAB.t + 1] = (now - LAB.last) * 1000 end LAB.last = now end) end
LAB.stats = function() local t = LAB.t table.sort(t) local s = 0 for _, v in ipairs(t) do s = s + v end
  LAB.recording = false
  if #t < 20 then return "too few frames" end
  local out = string.format("frames %d avg %.1f ms (%.0f fps), slowest 5%% from %.1f ms (%.0f fps), slowest 1%% from %.1f ms (%.0f fps)", #t, s/#t, 1000*#t/s, t[math.floor(#t*0.95)], 1000/t[math.floor(#t*0.95)], t[math.floor(#t*0.99)], 1000/t[math.floor(#t*0.99)])
  LAB.t = {} return out end
print("recorder ready")