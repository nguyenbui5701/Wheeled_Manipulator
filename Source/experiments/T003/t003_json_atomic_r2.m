function t003_json_atomic_r2(dst,data)
tmp=[dst '.partial']; assert(~isfile(tmp)&&~isfile(dst));
t003_json(tmp,data); t003_publish_r2(tmp,dst);
end
