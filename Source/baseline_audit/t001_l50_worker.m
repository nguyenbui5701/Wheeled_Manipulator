function t001_l50_worker(inputs,scratch,out,id,modeldir,expectedHash)
% Separate diagnostic copy; never save or edit the immutable input SLX.
cap=contains(id,'CAP60'); prep=endsWith(id,'_COMPILE');
assert(any(strcmp(id,{'L50_COMPILE','L50','L50_CAP60_COMPILE','L50_CAP60'})),'T001:Case','Unknown diagnostic case.');
r=struct('case_id',id,'status','STARTED','stage','admission','error','');
try
    wrapper=fileparts(mfilename('fullpath'));
    cd(scratch); restoredefaultpath;
    addpath(wrapper,'-begin'); addpath(inputs,'-begin');
    r.pre=t001_inventory(inputs);
    r.matlab=version; r.release=version('-release'); r.arch=computer;
    r.os=system_dependent('getos'); r.products=ver;
    r.simulink_license=license('test','Simulink');
    r.optimization_license=license('test','Optimization_Toolbox');
    r.warning_state=warning('query','all');
    assert(r.simulink_license && ~isempty(ver('simulink')),'T001:Simulink','Simulink unavailable.');
    for name={'controller','sys','plot_result'}
        n=name{1};
        assert(strcmpi(which(n),fullfile(inputs,[n '.m'])),'T001:PathShadow','Unexpected resolution for %s',n);
    end
    % File generation only in private scratch, not in the read-only original directory.
    cg=fullfile(scratch,['codegen_' id]); ca=fullfile(scratch,['cache_' id]);
    mkdir(cg); mkdir(ca);
    Simulink.fileGenControl('set','CacheFolder',ca,'CodeGenFolder',cg);
    r.stage='load_model';
    m='chap4_2sim';
    modelFile=fullfile(modeldir,[m '.slx']);
    r.stage='diagnostic_copy';
    if prep
        assert(~isfile(modelFile),'T001:ModelExists','Diagnostic copy already exists.');
        [ok,msg]=copyfile(fullfile(inputs,[m '.slx']),modelFile); assert(ok,'T001:Copy','%s',msg);
        [ok,msg]=fileattrib(modelFile,'+w'); assert(ok,'T001:WritableCopy','%s',msg);
        r.copy_original_sha256=t001_sha256(modelFile);
        assert(strcmp(r.copy_original_sha256,r.pre(4).sha256),'T001:CopyHash','Copy mismatch.');
        load_system(modelFile);
        r.settings_before=snapshot(m);
        assert(strcmp(r.settings_before.StopTime,'20'),'T001:OriginalStop','Unexpected original horizon.');
        r.root_blocks_before=find_system(m,'SearchDepth',1,'Type','Block');
        set_param(m,'StopTime','50');
        r.changes={'StopTime: 20 -> 50'};
        if cap
            insertcap(m);
            r.changes=[r.changes,{'Insert vector Saturation: LowerLimit=-60, UpperLimit=60',...
                'Replace Demux/1 -> S-Function1/1 with Demux/1 -> T001_Saturation -> S-Function1/1',...
                'Preserve utol command logger; add tau_cmd pre and tau_log post Array loggers'}];
        end
        after=snapshot(m); before=r.settings_before; before.StopTime='50';
        assert(isequal(after,before),'T001:ConfigChange','Unexpected audited configuration change.');
        r.root_blocks_after=find_system(m,'SearchDepth',1,'Type','Block');
        expectedBlocks=r.root_blocks_before;
        if cap
            expectedBlocks=[expectedBlocks;{[m '/T001_Saturation'];[m '/T001_tau_cmd'];[m '/T001_tau_log']}];
        end
        assert(isequal(sort(expectedBlocks),sort(r.root_blocks_after)),'T001:BlockChange','Unexpected block additions/removals.');
        assert(strcmpi(get_param(m,'FileName'),modelFile),'T001:ModelPath','Refusing to save unexpected model path.');
        save_system(m);
        bdclose(m);
        r.model_sha256=t001_sha256(modelFile);
        r.serialization_note='Saved private diagnostic copy with R2023b serialization; logical edits listed, not bytewise equivalence.';
    else
        r.model_sha256=t001_sha256(modelFile);
        assert(strcmp(r.model_sha256,expectedHash),'T001:DiagnosticHash','Diagnostic copy differs from compiled copy.');
    end
    load_system(modelFile);
    assert(strcmpi(get_param(m,'FileName'),modelFile),'T001:ModelPath','Unexpected diagnostic model path.');
    p={'StartTime','StopTime','Solver','SolverType','FixedStep','MaxStep','RelTol','AbsTol',...
       'SaveTime','TimeSaveName','SaveOutput','OutputSaveName','SaveFormat','ReturnWorkspaceOutputs'};
    for k=1:numel(p), r.settings.(p{k})=get_param(m,p{k}); end
    assert(str2double(r.settings.StartTime)==0 && str2double(r.settings.StopTime)==50 && ...
        strcmp(r.settings.Solver,'ode3') && strcmp(r.settings.SolverType,'Fixed-step') && ...
        str2double(r.settings.FixedStep)==.01 && strcmp(r.settings.ReturnWorkspaceOutputs,'off') && ...
        strcmp(r.settings.SaveFormat,'Array') && strcmp(r.settings.SaveTime,'on') && ...
        strcmp(r.settings.TimeSaveName,'tout'),'T001:Settings','Unexpected original settings.');
    params=fieldnames(get_param(m,'ObjectParameters'));
    cb=params(endsWith(params,'Fcn'));
    r.callbacks=struct;
    for k=1:numel(cb)
        v=get_param(m,cb{k});
        if ischar(v), r.callbacks.(cb{k})=v; end
    end
    ctrl=[m '/S-Function']; plant=[m '/S-Function1'];
    dc=[m '/Demux']; dp=[m '/Demux1'];
    assert(strcmp(get_param(ctrl,'FunctionName'),'controller') && strcmp(get_param(plant,'FunctionName'),'sys'));
    assert(strcmp(get_param(dc,'Outputs'),'2') && strcmp(get_param(dp,'Outputs'),'2'));
    assert(isempty(find_system(m,'BlockType','RateLimiter')));
    sats=find_system(m,'BlockType','Saturate');
    assert(numel(sats)==double(cap),'T001:Saturation','Unexpected saturation count.');
    c=get_param(ctrl,'PortHandles'); p=get_param(plant,'PortHandles');
    d=get_param(dc,'PortHandles'); f=get_param(dp,'PortHandles');
    assert(src(c.Inport(1))==f.Outport(1));
    if cap
        sat=[m '/T001_Saturation']; hsat=get_param(sat,'PortHandles');
        assert(strcmp(sats{1},sat)&&strcmp(get_param(sat,'UpperLimit'),'60')&&...
            strcmp(get_param(sat,'LowerLimit'),'-60'),'T001:Limit','Unexpected saturation limits.');
        assert(src(hsat.Inport(1))==d.Outport(1)&&src(p.Inport(1))==hsat.Outport(1),'T001:CapWire','Incorrect plant input topology.');
    else
        assert(src(p.Inport(1))==d.Outport(1),'T001:DirectWire','Incorrect original torque wire.');
    end
    assert(src(d.Inport(1))==c.Outport(1) && src(f.Inport(1))==p.Outport(1));
    vars={'t','y','y1','utol','q_dq'};
    clock=get_param([m '/Clock'],'PortHandles');
    sources=[clock.Outport(1),f.Outport(1),d.Outport(2),d.Outport(1),f.Outport(2)];
    if cap
        vars=[vars,{'tau_cmd','tau_log'}]; sources=[sources,d.Outport(1),hsat.Outport(1)];
    end
    blocks=find_system(m,'SearchDepth',1,'BlockType','ToWorkspace');
    assert(numel(blocks)==numel(vars),'T001:LogCount','Unexpected workspace block count.');
    r.logs=struct;
    for k=1:numel(vars)
        n=vars{k};
        hit=blocks(cellfun(@(b)strcmp(get_param(b,'VariableName'),n),blocks));
        assert(numel(hit)==1,'T001:LogBlock','Missing/duplicate logger %s',n);
        h=get_param(hit{1},'PortHandles'); assert(src(h.Inport(1))==sources(k),'T001:Wire','Logger wire mismatch.');
        s=struct('block',hit{1},'format',get_param(hit{1},'SaveFormat'),...
            'sample_time',get_param(hit{1},'SampleTime'),'decimation',get_param(hit{1},'Decimation'),...
            'max_points',get_param(hit{1},'MaxDataPoints'));
        assert(strcmp(s.format,'Array') && str2double(s.sample_time)==-1 && ...
            str2double(s.decimation)==1 && isinf(str2double(s.max_points)),'T001:Logging','Logger settings mismatch.');
        r.logs.(n)=s;
    end
    r.direct_wire_verified=~cap; r.cap_wire_verified=cap;
    if cap, r.limit_Nm=60; end
    t001_json(fullfile(out,'preflight.json'),r);
    if prep
        r.stage='compile';
        feval(m,[],[],[],'compile');
        term=onCleanup(@()feval(m,[],[],[],'term'));
        b={ctrl,plant,dc,dp}; keys={'controller','plant','demux','demux1'};
        expectIn={13,4,38,23}; expectOut={38,23,[4 34],[13 10]};
        if cap, b=[b,{sat}]; keys=[keys,{'saturation'}]; expectIn=[expectIn,{4}]; expectOut=[expectOut,{4}]; end
        for k=1:numel(b)
            w=get_param(b{k},'CompiledPortWidths');
            r.compiled.(keys{k})=w;
        end
        for k=1:numel(b)
            w=r.compiled.(keys{k});
            assert(isequal(w.Inport(:)',expectIn{k}) && isequal(w.Outport(:)',expectOut{k}),...
              'T001:CompiledWidth','Compiled port width mismatch at %s',b{k});
        end
        clear term;
    else
        r.stage='simulate';
        % Original ReturnWorkspaceOutputs=off. Do not set parameters or reset legacy globals.
        evalin('base','sim(''chap4_2sim'');');
        r.stage='capture';
        raw=collect();
        save(fullfile(out,'raw.mat'),'-struct','raw','-v7.3');
        r.raw_sha256=t001_sha256(fullfile(out,'raw.mat'));
        r.stage='validate';
        names={'t','tout','y','y1','utol','q_dq'};
        widths=[1 1 13 34 4 10]; N=5001;
        if cap, names=[names,{'tau_cmd','tau_log'}]; widths=[widths,4,4]; end
        for k=1:numel(names)
            n=names{k};
            assert(isfield(raw,n),'T001:MissingLog','Missing %s',n);
            v=raw.(n); r.dimensions.(n)=size(v);
            assert(isnumeric(v)&&isreal(v)&&isequal(size(v),[N widths(k)])&&all(isfinite(v(:))),...
                'T001:InvalidLog','Invalid size or nonfinite log %s',n);
        end
        grid=(0:5000)'*.01;
        assert(all(diff(raw.t)>0)&&max(abs(raw.t-grid))<=1e-9 && isequal(raw.t,raw.tout),...
            'T001:Alignment','Incomplete horizon, clock/tout mismatch or unexpected time grid.');
        r.actual_stop=raw.t(end);
        r.alignment='Fixed-step grid and exact clock/tout, matching rows and inherited no-decimation loggers; Array has no independent per-signal timestamps.';
        if cap
            assert(isequal(raw.tau_cmd,raw.utol),'T001:CommandLog','Pre-saturation logger differs from utol.');
            assert(isequal(raw.tau_log,min(max(raw.tau_cmd,-60),60)),'T001:AppliedLog','Applied torque is not exact elementwise saturation.');
            r.torque_source='tau_log verified post-saturation plant input'; applied=raw.tau_log;
            r.clipped_samples_per_axis=sum(abs(raw.tau_cmd)>60,1);
            r.max_command_applied_difference=max(abs(raw.tau_cmd-raw.tau_log),[],1);
        else
            r.torque_source='utol verified direct plant input'; applied=raw.utol;
        end
        r.stage='metrics';
        metrics=t001_metrics(raw.t,raw.y(:,1:4),raw.y(:,5:8),raw.y1(:,11:14),...
            raw.y1(:,15:18),raw.y1(:,[19 19 20 20]),applied,50);
        metrics.command_peak_axis=max(abs(raw.utol),[],1);
        metrics.command_peak=max(metrics.command_peak_axis);
        if cap
            paper=[.0081,.0209,.0175,.0104];
            metrics.paper_rmse=paper;
            metrics.paper_relative_error=(metrics.grid.RMSE_axis-paper)./paper;
            metrics.paper_tolerance_met=all(abs(metrics.paper_relative_error)<=.10);
        end
        t001_json(fullfile(out,'metrics.json'),metrics);
        r.stage='historical_and_plots';
        t001_postprocess(inputs,fullfile(out,'raw.mat'),out,id,50);
    end
    r.stage='post_hash';
    r.post=t001_inventory(inputs);
    assert(strcmp(t001_sha256(modelFile),r.model_sha256),'T001:DiagnosticMutation','Diagnostic file changed during runtime.');
    r.status='PASS'; t001_json(fullfile(out,'receipt.json'),r);
    bdclose(m);
catch ME
    r.status='FAIL'; r.error=getReport(ME,'extended','hyperlinks','off');
    try, r.post=t001_inventory(inputs); catch E, r.integrity_error=E.message; end
    % Preserve any partial workspace variables, explicitly not validated raw data.
    try
        raw=collect();
        if ~isempty(fieldnames(raw)) && ~isfile(fullfile(out,'raw.mat'))
            save(fullfile(out,'partial_unvalidated.mat'),'-struct','raw','-v7.3');
            r.partial_sha256=t001_sha256(fullfile(out,'partial_unvalidated.mat'));
        end
    catch E, r.partial_error=E.message; end
    t001_json(fullfile(out,'receipt.json'),r);
    rethrow(ME);
end
end
function p=src(in)
l=get_param(in,'Line'); assert(l~=-1,'T001:Wire','Unconnected input.');
p=get_param(l,'SrcPortHandle');
while p==-1
    l=get_param(l,'LineParent'); assert(l~=-1,'T001:Wire','No source port.');
    p=get_param(l,'SrcPortHandle');
end
end
function a=collect()
a=struct;
for name={'t','tout','y','y1','utol','q_dq','yout','tau_cmd','tau_log'}
    n=name{1};
    if evalin('base',sprintf('exist(''%s'',''var'')',n))
        a.(n)=evalin('base',n);
    end
end
end

function s=snapshot(m)
names={'StartTime','StopTime','Solver','SolverType','FixedStep','MaxStep','RelTol','AbsTol',...
    'SaveTime','TimeSaveName','SaveOutput','OutputSaveName','SaveFormat','ReturnWorkspaceOutputs'};
s=struct;
for k=1:numel(names), n=names{k}; s.(n)=get_param(m,n); end
end
function insertcap(m)
d=get_param([m '/Demux'],'PortHandles'); p=get_param([m '/S-Function1'],'PortHandles');
assert(src(p.Inport(1))==d.Outport(1),'T001:OriginalWire','Original torque wire missing.');
add_block('simulink/Discontinuities/Saturation',[m '/T001_Saturation'],...
    'UpperLimit','60','LowerLimit','-60','Position',[390 320 450 350]);
% Remove only the branch to the plant, retain the original utol logger.
delete_line(m,'Demux/1','S-Function1/1');
add_line(m,'Demux/1','T001_Saturation/1','autorouting','on');
add_line(m,'T001_Saturation/1','S-Function1/1','autorouting','on');
for k=1:2
    names={'tau_cmd','tau_log'}; n=names{k};
    add_block('simulink/Sinks/To Workspace',[m '/T001_' n],'VariableName',n,...
        'SaveFormat','Array','SampleTime','-1','MaxDataPoints','inf','Decimation','1',...
        'Position',[500 330+60*k 600 355+60*k]);
    if k==1, from='Demux/1'; else, from='T001_Saturation/1'; end
    add_line(m,from,['T001_' n '/1'],'autorouting','on');
end
end
