% Script to load .csv lists of adjacency matrices and the corresponding 
% coordinates. 
% The resulting graphs should be visualized and saved in a .csv file.
%
% D.P & O.S for the "HPC Course" at USI and
%                   "HPC Lab for CSE" at ETH Zurich

addpaths_GP;

% Directories
inputDir = '../Datasets/Countries_Meshes/csv';
outputDir = '../Datasets/Countries_Meshes/mat';
resultsDir = '../results';

% Create output directories if necessary
if ~exist(outputDir,'dir')
    mkdir(outputDir);
end

if ~exist(resultsDir,'dir')
    mkdir(resultsDir);
end

% Find all adjacency CSV files
files = dir(fullfile(inputDir,'*-adj.csv'));

% Process each country
for k = 1:length(files)

    % Extract country name and number of vertices
    filename = files(k).name;
    prefix = erase(filename,'-adj.csv');

    fprintf('\nProcessing %s\n',prefix);

    % Step 1: Load the CSV files
    edges = readmatrix(fullfile(inputDir,filename), ...
                       'NumHeaderLines',1);

    coords = readmatrix(fullfile(inputDir, ...
                        [prefix '-pts.csv']), ...
                        'NumHeaderLines',1);

    n = size(coords,1);

    % Step 2: Construct the sparse adjacency matrix
    i = edges(:,1);
    j = edges(:,2);

    W = sparse([i;j],[j;i],1,n,n);

    % Ensure that all nonzero entries are equal to 1
    W = spones(W);

    % Remove self-loops, if present
    W = W - spdiags(diag(W),0,n,n);

    % Verify the resulting matrices
    assert(issymmetric(W),'W is not symmetric');
    assert(issparse(W),'W is not sparse');
    assert(size(coords,2)==2,'Invalid coordinates');

    fprintf('Vertices: %d\n',n);
    fprintf('Edges: %d\n',nnz(W)/2);
    fprintf('Symmetric: %d\n',issymmetric(W));
    fprintf('Sparse: %d\n',issparse(W));

    % Step 3: Visualize Norway and Vietnam!!
    if startsWith(prefix,'NO-') || ...
       startsWith(prefix,'VN-')

        fig = figure('Visible','off');

        gplotg(W,coords);

        if startsWith(prefix,'NO-')
            title('Norway');
        else
            title('Vietnam');
        end

        exportgraphics(fig, ...
            fullfile(resultsDir,[prefix '.png']), ...
            'Resolution',300);

        close(fig);
    end

    % Step 4: Save the graph and its coordinates
    save(fullfile(outputDir,[prefix '.mat']), ...
         'W','coords');

end

fprintf('\nAll country graphs processed successfully.\n');
