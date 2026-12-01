%% run_drug_MIMO.m -- both setpoint cases, both tunings, exports the two report figures
mdl = 'drug_MIMO';  tStep = 40;
load_system(mdl);  set_param(mdl, 'StopTime', '100', 'ReturnWorkspaceOutputs', 'on');
Kc2 = 0.697/(2*12);  Ki2 = 1/0.697;  Ki1 = 1/2.12;
designs = struct('label', {'non-interacting (\lambda = 4, 2 min)', 'MAP loop detuned (\lambda = 8, 2 min)'}, ...
                 'Kc1', {2.12/(4*3), 2.12/(8*3)}, 'col', {[0.84 0.15 0.16], [0.12 0.18 0.84]});
cases   = struct('name', {'fig_loop1_setpoint','fig_loop2_setpoint'}, 'dMAP', {-10, 0}, 'dCO', {0, 15}, ...
                 'title', {'Loop 1 (MAP \leftarrow DPM): MAP 105 \rightarrow 95 mmHg, both loops closed', ...
                           'Loop 2 (CO \leftarrow SNP): CO 215 \rightarrow 230 ml/min/kg, both loops closed'});
for c = 1:numel(cases)
    dMAP = cases(c).dMAP;  dCO = cases(c).dCO;  d = dMAP + dCO;
    fig = figure('Position', [100 100 1000 340]);
    for k = 1:numel(designs)
        Kc1 = designs(k).Kc1;
        out = sim(mdl);
        [t, yM] = getsig(out, 'MAP');  [~, yC] = getsig(out, 'CO');
        [~, uD] = getsig(out, 'DPM');  [~, uS] = getsig(out, 'SNP');
        pre = (t >= tStep-3) & (t < tStep);   x = t - tStep;
        yM = yM - mean(yM(pre));  yC = yC - mean(yC(pre));
        if c == 1, yc = yM; yo = yC; else, yc = yC; yo = yM; end
        subplot(1,3,1); hold on; plot(x, yc, 'Color', designs(k).col);
        subplot(1,3,2); hold on; plot(x, yo, 'Color', designs(k).col);
        subplot(1,3,3); hold on; plot(x, uD-5, 'Color', designs(k).col); plot(x, uS-5, '--', 'Color', designs(k).col);
        fin = t >= 90;
        fprintf('%s | %s\n  final infusions: DPM %.2f  SNP %.2f   (final dMAP %.1f, dCO %.1f)\n', ...
                cases(c).name, designs(k).label, mean(uD(fin)), mean(uS(fin)), mean(yM(fin)), mean(yC(fin)));
    end
    subplot(1,3,1); plot([-2 0 0 60], [0 0 d d], 'k:');
    ttl = {'controlled output','other output','infusion rates (solid DPM, dashed SNP)'};
    if c == 1, yl = {'MAP change (mmHg)','CO change (ml/min/kg)'}; else, yl = {'CO change (ml/min/kg)','MAP change (mmHg)'}; end
    for p = 1:3, subplot(1,3,p); grid on; xlim([-2 60]); xlabel('time since setpoint change (min)'); title(ttl{p}); end
    subplot(1,3,1); ylabel(yl{1}); subplot(1,3,2); ylabel(yl{2}); subplot(1,3,3); ylabel('\Delta u (\mug/kg/min)');
    subplot(1,3,1); legend({designs.label, 'setpoint'}, 'Location', 'southeast', 'FontSize', 7);
    sgtitle(cases(c).title);
    exportgraphics(fig, [cases(c).name '.pdf'], 'ContentType', 'vector');
end

function [t, y] = getsig(out, name)
    v = out.get(name);
    if isa(v, 'timeseries'), t = v.Time; y = squeeze(v.Data);
    else, t = out.get('t'); if isa(t, 'timeseries'), t = t.Time; end, y = squeeze(v); end
end
