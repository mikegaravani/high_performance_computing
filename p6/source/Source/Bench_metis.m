function [cut_recursive,cut_kway] = Bench_metis(picture)
% Compare recursive bisection and direct k-way partitioning,
% as implemented in the Metis 5.0.2 library.

%  Add necessary paths
addpaths_GP;

% Graphs in question
names = {
    'Luxembourg'
    'usroads-48'
    'Greece'
    'Switzerland'
    'Vietnam'
    'Norway'
    'Russia'
};

files = {
    'luxembourg_osm.mat'
    'usroads.mat'
    'GR-3117.mat'
    'CH-4468.mat'
    'VN-4031.mat'
    'NO-9935.mat'
    'RU-40527.mat'
};

partitions = [16,32];

% Initialize the result matrices
cut_recursive = zeros(2,length(files));
cut_kway = zeros(2,length(files));

% Directory for results
resultsDir = '../results';

if ~exist(resultsDir,'dir')
    mkdir(resultsDir);
end

% METIS options
options.seed = 1;
options.ufactor = 30;

options_kway = options;
options_kway.objtype = 'cut';

fprintf('\nMETIS partitioning benchmark\n');

% Loop over all graphs
for k = 1:length(files)

    % Step 1: Initialize the case
    data = load(files{k});

    if isfield(data,'Problem')

        % Road network datasets
        W = data.Problem.A;
        coords = data.Problem.aux.coord;

    else

        % Country graphs from Exercise 2.2
        W = data.W;
        coords = data.coords;

    end

    % Ensure sparse, unweighted adjacency matrix
    W = spones(sparse(W));

    % Ensure symmetry
    W = spones(W + W');

    % Remove self-loops
    n = size(W,1);
    W = W - spdiags(diag(W),0,n,n);

    % Extract the connected USA road network
    if strcmp(names{k},'usroads-48')

        components = conncomp(graph(W));

        component_sizes = accumarray(components(:),1);

        [~,largest] = max(component_sizes);

        keep = components == largest;

        W = W(keep,keep);
        coords = coords(keep,:);

    end

    n = size(W,1);

    % Validate the graph
    assert(issparse(W));
    assert(issymmetric(W));
    assert(size(coords,1) == n);

    fprintf('\nGraph: %s\n',names{k});
    fprintf('Vertices: %d\n',n);
    fprintf('Edges: %d\n',nnz(W)/2);

    fprintf('%12s %12s %12s\n', ...
        'Partitions','Recursive','K-way');

    % Step 2: Partition into 16 and 32 subsets
    for j = 1:length(partitions)

        p = partitions(j);

        % a) Recursive bisection using METIS
        [map_recursive,edgecut_recursive] = metismex( ...
            'PartGraphRecursive',W,p,options);

        % b) Direct k-way partitioning using METIS
        [map_kway,edgecut_kway] = metismex( ...
            'PartGraphKway',W,p,options_kway);

        % Validate the partitions
        assert(numel(map_recursive) == n);
        assert(numel(map_kway) == n);

        assert(numel(unique(map_recursive)) == p);
        assert(numel(unique(map_kway)) == p);

        % Calculate the actual number of cut edges
        cut_recursive(j,k) = cutsize(W,map_recursive);
        cut_kway(j,k) = cutsize(W,map_kway);

        % Check against the METIS output
        assert(cut_recursive(j,k) == edgecut_recursive);
        assert(cut_kway(j,k) == edgecut_kway);

        % Print results
        fprintf('%12d %12d %12d\n', ...
            p,cut_recursive(j,k),cut_kway(j,k));

        % Step 3: Visualize the 32-way partitions
        % for Luxembourg, USA and Russia
        if picture && p == 32 && ...
                (k == 1 || k == 2 || k == 7)

            maps = {map_recursive,map_kway};
            methods = {'Recursive','Kway'};

            for m = 1:2

                fig = figure('Visible','off', ...
                    'Color','w', ...
                    'Position',[100 100 1000 800]);

                hold on;

                % Assign a different color to each partition
                labels = unique(maps{m});
                colors = 0.8*hsv(p);

                for q = 1:length(labels)

                    idx = find(maps{m} == labels(q));

                    % Plot edges within this partition
                    A_part = triu(W(idx,idx),1);

                    h = gplotg(A_part,coords(idx,:),'-');

                    set(h,'Color',colors(q,:), ...
                          'LineWidth',0.5);

                end

                axis equal;
                axis tight;
                axis off;

                edgecut = cutsize(W,maps{m});

                title(sprintf( ...
                    '%s - %s - 32 partitions - Cut: %d', ...
                    names{k},methods{m},edgecut));

                hold off;

                % Save the figure
                filename = sprintf('%s_%s_32.png', ...
                    names{k},methods{m});

                exportgraphics(fig, ...
                    fullfile(resultsDir,filename), ...
                    'Resolution',300);

                close(fig);

                fprintf('Saved %s\n',filename);

            end

        end

    end

end

% Display final results
fprintf('\nRecursive bisection results:\n');

T_recursive = array2table(cut_recursive, ...
    'VariableNames',matlab.lang.makeValidName(names));

T_recursive = addvars(T_recursive,partitions(:), ...
    'Before',1,'NewVariableNames','Partitions');

disp(T_recursive);

fprintf('\nDirect k-way partitioning results:\n');

T_kway = array2table(cut_kway, ...
    'VariableNames',matlab.lang.makeValidName(names));

T_kway = addvars(T_kway,partitions(:), ...
    'Before',1,'NewVariableNames','Partitions');

disp(T_kway);

% Save tables
writetable(T_recursive, ...
    fullfile(resultsDir,'Table3_recursive.csv'));

writetable(T_kway, ...
    fullfile(resultsDir,'Table3_kway.csv'));

save(fullfile(resultsDir,'Table3_metis.mat'), ...
    'cut_recursive','cut_kway','names','partitions');

fprintf('\nMETIS benchmark completed successfully.\n');

end