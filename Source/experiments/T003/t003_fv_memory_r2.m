function q=t003_fv_memory_r2()
% Windows lifetime peak, not resettable; do not claim exact per-phase peak.
[m,s]=memory;
p=System.Diagnostics.Process.GetCurrentProcess();
c=onCleanup(@()p.Dispose()); p.Refresh();
q=struct('pid',double(p.Id),'working_set',double(p.WorkingSet64),'lifetime_peak',double(p.PeakWorkingSet64),'matlab_reserved',double(m.MemUsedMATLAB),'available',double(s.PhysicalMemory.Available));
assert(q.working_set>0&&q.lifetime_peak>=q.working_set&&q.available>0);
end
