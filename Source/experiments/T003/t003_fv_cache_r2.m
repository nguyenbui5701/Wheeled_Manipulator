function v=t003_fv_cache_r2(r)
v=[r.e;r.ev;r.tau_cmd;r.tau_log;r.kb;r.t;r.weight_norm;double(r.ok)];
assert(isequal(size(v),[23 1])&&all(isfinite(v)));
end
