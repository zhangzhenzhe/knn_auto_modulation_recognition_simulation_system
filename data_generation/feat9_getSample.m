%% Clean up
clear all;
clc;

rows = 10;
sigLen = 500;
NFeatures = 9;
sample_data = zeros(rows, NFeatures + 1);

%% Simulation parameters

%% Simulate
    %BPSK
    % Generate random data
    data = randi([0 1], rows, sigLen);

    % QAM mapping
    [data1] = data';
    data_cell = mat2cell(data1,sigLen,ones(1,rows));
    signalData = cellfun(@(x) BPSKModulator(x), data_cell, 'UniformOutput',false);
    %signalData = cellfun(@(x) qammod(x, 2, 'InputType', 'bit', 'UnitAveragePower', true), data_cell, 'UniformOutput',false);
    signalData1 = cell2mat(signalData);
    signalData2 = mat2cell(signalData1',ones(1,rows),sigLen);

    % get cumulants
    cumulants = cellfun(@(x) feat9_func_get_cumulants(x), signalData2, 'UniformOutput',false);
    cumulantsMat = cell2mat(cumulants);

    for row = 1: rows
        for i = 1:NFeatures
                sample_data(row, i) = cumulantsMat(row, i);
        end
        sample_data(row, NFeatures + 1) = 2;
    end

    %QPSK
    % Generate random data
    data = randi([0 1], rows, 2*sigLen);

    % QAM mapping
    [data1] = data';
    data_cell = mat2cell(data1,2*sigLen,ones(1,rows));
    signalData = cellfun(@(x) QPSKModulator(x), data_cell, 'UniformOutput',false);
    %signalData = cellfun(@(x) qammod(x, 4, 'InputType', 'bit', 'UnitAveragePower', true), data_cell, 'UniformOutput',false);
    signalData1 = cell2mat(signalData);
    signalData2 = mat2cell(signalData1',ones(1,rows),sigLen);

    % get cumulants
    cumulants = cellfun(@(x) feat9_func_get_cumulants(x), signalData2, 'UniformOutput',false);
    cumulantsMat = cell2mat(cumulants);

    for row = 1: rows
        row_r = rows + row;
        for i = 1:NFeatures
                sample_data(row_r, i) = cumulantsMat(row, i);
        end
        sample_data(row_r, NFeatures + 1) = 4;
    end

 %16QAM
    % Generate random data
    data = randi([0 1], rows, 4*sigLen);

    % QAM mapping
    [data1] = data';
    data_cell = mat2cell(data1,4*sigLen,ones(1,rows));
    signalData = cellfun(@(x) qammod(x, 16, 'InputType', 'bit', 'UnitAveragePower', true), data_cell, 'UniformOutput',false);
    signalData1 = cell2mat(signalData);
    signalData2 = mat2cell(signalData1',ones(1,rows),sigLen);

    % get cumulants
    cumulants = cellfun(@(x) feat9_func_get_cumulants(x), signalData2, 'UniformOutput',false);
    cumulantsMat = cell2mat(cumulants);

    for row = 1: rows
        row_r = 2*rows + row;
        for i = 1:NFeatures
                sample_data(row_r, i) = cumulantsMat(row, i);
        end
        sample_data(row_r, NFeatures + 1) = 16;
    end

 %64QAM
    % Generate random data
    data = randi([0 1], rows, 6*sigLen);
    % QAM mapping
    [data1] = data';
    data_cell = mat2cell(data1,6*sigLen,ones(1,rows));
    signalData = cellfun(@(x) qammod(x, 64, 'InputType', 'bit', 'UnitAveragePower', true), data_cell, 'UniformOutput',false);
    signalData1 = cell2mat(signalData);
    signalData2 = mat2cell(signalData1',ones(1,rows),sigLen);

    % get cumulants
    cumulants = cellfun(@(x) feat9_func_get_cumulants(x), signalData2, 'UniformOutput',false);
    cumulantsMat = cell2mat(cumulants);

    for row = 1: rows
        row_r = 3*rows + row;
        for i = 1:NFeatures
                sample_data(row_r, i) = cumulantsMat(row, i);
        end
        sample_data(row_r, NFeatures + 1) = 64;
    end

filename = ['digits', filesep, 'feat9_sample.dat'];
dlmwrite(filename, sample_data, 'delimiter', '\t', 'newline', 'pc');

disp('Training data saved.');

%% ============================================================
%% Auto-generate test data
%% ============================================================
disp('Now generating test data...');

%% BPSK Test Data
disp('--- BPSK test data ---');
test_rows = 1000;
test_cols = sigLen;
test_NFeatures = NFeatures;
SNR_list = [-4, -2, 0, 2, 4, 6, 8, 10];
for idx = 1:length(SNR_list)
    snr = SNR_list(idx);
    test_data = zeros(test_rows, test_NFeatures);
    data = randi([0 1], test_rows, test_cols);
    data1 = data';
    data_cell = mat2cell(data1, test_cols, ones(1, test_rows));
    signalData = cellfun(@(x) BPSKModulator(x), data_cell, 'UniformOutput', false);
    signalDataMat = cell2mat(signalData);
    dataMod = mat2cell(signalDataMat', ones(1, test_rows), test_cols);
    dataRx = cellfun(@(x) awgn(x, snr), dataMod, 'UniformOutput', false);
    cumulants = cellfun(@(x) feat9_func_get_cumulants(x), dataRx, 'UniformOutput', false);
    cumulantsMat = cell2mat(cumulants);
    for row = 1:test_rows
        for j = 1:test_NFeatures
            test_data(row, j) = cumulantsMat(row, j);
        end
    end
    fname = ['digits', filesep, 'feat9_testBPSK-', num2str(snr), '.dat'];
    dlmwrite(fname, test_data, 'delimiter', '\t', 'newline', 'pc');
    disp(['  SNR = ', num2str(snr), ' dB done.']);
end
disp('BPSK test data done.');

%% QPSK Test Data
disp('--- QPSK test data ---');
test_cols = sigLen * 2;
for idx = 1:length(SNR_list)
    snr = SNR_list(idx);
    test_data = zeros(test_rows, test_NFeatures);
    data = randi([0 1], test_rows, test_cols);
    data1 = data';
    data_cell = mat2cell(data1, test_cols, ones(1, test_rows));
    signalData = cellfun(@(x) QPSKModulator(x), data_cell, 'UniformOutput', false);
    signalDataMat = cell2mat(signalData);
    dataMod = mat2cell(signalDataMat', ones(1, test_rows), test_cols/2);
    dataRx = cellfun(@(x) awgn(x, snr), dataMod, 'UniformOutput', false);
    cumulants = cellfun(@(x) feat9_func_get_cumulants(x), dataRx, 'UniformOutput', false);
    cumulantsMat = cell2mat(cumulants);
    for row = 1:test_rows
        for j = 1:test_NFeatures
            test_data(row, j) = cumulantsMat(row, j);
        end
    end
    fname = ['digits', filesep, 'feat9_testQPSK-', num2str(snr), '.dat'];
    dlmwrite(fname, test_data, 'delimiter', '\t', 'newline', 'pc');
    disp(['  SNR = ', num2str(snr), ' dB done.']);
end
disp('QPSK test data done.');

%% 16QAM Test Data
disp('--- 16QAM test data ---');
test_cols = sigLen * 4;
SNR_16QAM = [0, 5, 10, 15, 20, 25, 30, 35, 40];
for idx = 1:length(SNR_16QAM)
    snr = SNR_16QAM(idx);
    test_data = zeros(test_rows, test_NFeatures);
    data = randi([0 1], test_rows, test_cols);
    data1 = data';
    data_cell = mat2cell(data1, test_cols, ones(1, test_rows));
    signalData = cellfun(@(x) qammod(x, 16, 'InputType', 'bit', 'UnitAveragePower', true), data_cell, 'UniformOutput', false);
    signalDataMat = cell2mat(signalData);
    dataMod = mat2cell(signalDataMat', ones(1, test_rows), test_cols/4);
    dataRx = cellfun(@(x) awgn(x, snr), dataMod, 'UniformOutput', false);
    cumulants = cellfun(@(x) feat9_func_get_cumulants(x), dataRx, 'UniformOutput', false);
    cumulantsMat = cell2mat(cumulants);
    for row = 1:test_rows
        for j = 1:test_NFeatures
            test_data(row, j) = cumulantsMat(row, j);
        end
    end
    fname = ['digits', filesep, 'feat9_test16QAM-', num2str(snr), '.dat'];
    dlmwrite(fname, test_data, 'delimiter', '\t', 'newline', 'pc');
    disp(['  SNR = ', num2str(snr), ' dB done.']);
end
disp('16QAM test data done.');

disp('========================================');
disp('All data generation complete!');
fprintf('Training: digits\\feat9_sample.dat (%d samples)\n', 4*rows);
fprintf('BPSK test:  digits\\feat9_testBPSK-*.dat  (%d files x %d samples)\n', length(SNR_list), test_rows);
fprintf('QPSK test:  digits\\feat9_testQPSK-*.dat  (%d files x %d samples)\n', length(SNR_list), test_rows);
fprintf('16QAM test: digits\\feat9_test16QAM-*.dat (%d files x %d samples)\n', length(SNR_16QAM), test_rows);
