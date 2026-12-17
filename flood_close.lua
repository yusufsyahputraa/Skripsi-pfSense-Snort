init = function(args)
   local r = {}
   for i=1,32 do
      r[i] = wrk.format("GET", "/")
   end
   r[32] = wrk.format("GET", "/", {["Connection"] = "close"})
   req = table.concat(r)
end
request = function()
   return req
end
