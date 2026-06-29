%% Clean up
clear all;
clc;

lengths = [200, 500, 800, 1000];
rows = 10;
NFeatures = 5;

for idx = 1:length(lengths)
    L = lengths(idx);
    folderName = ['data_', num2str(L)];

    %% ===== 生成训练数据 sample.dat =====
    sample_data = zeros(4 * rows, NFeatures + 1);

    % --- BPSK ---
    data = randi([0 1], rows, L);
    [data1] = data';
    data_cell = mat2cell(data1, L, ones(1, rows));
    signalData = cellfun(@(x) BPSKModulator(x), data_cell, 'UniformOutput', false);
    signalData1 = cell2mat(signalData);
    signalData2 = mat2cell(signalData1', ones(1, rows), L);

    cumulants = cellfun(@(x) func_get_cumulants(x), signalData2, 'UniformOutput', false);
    cumulantsMat = cell2mat(cumulants);

    for row = 1:rows
        for i = 1:NFeatures
            sample_data(row, i) = cumulantsMat(row, i);
        end
        sample_data(row, NFeatures + 1) = 2;
    end

    % --- QPSK ---
    data = randi([0 1], rows, 2 * L);
    [data1] = data';
    data_cell = mat2cell(data1, 2 * L, ones(1, rows));
    signalData = cellfun(@(x) QPSKModulator(x), data_cell, 'UniformOutput', false);
    signalData1 = cell2mat(signalData);
    signalData2 = mat2cell(signalData1', ones(1, rows), L);

    cumulants = cellfun(@(x) func_get_cumulants(x), signalData2, 'UniformOutput', false);
    cumulantsMat = cell2mat(cumulants);

    for row = 1:rows
        row_r = rows + row;
        for i = 1:NFeatures
            sample_data(row_r, i) = cumulantsMat(row, i);
        end
        sample_data(row_r, NFeatures + 1) = 4;
    end

    % --- 16QAM ---
    data = randi([0 1], rows, 4 * L);
    [data1] = data';
    data_cell = mat2cell(data1, 4 * L, ones(1, rows));
    signalData = cellfun(@(x) qammod(x, 16, 'InputType', 'bit', 'UnitAveragePower', true), data_cell, 'UniformOutput', false);
    signalData1 = cell2mat(signalData);
    signalData2 = mat2cell(signalData1', ones(1, rows), L);

    cumulants = cellfun(@(x) func_get_cumulants(x), signalData2, 'UniformOutput', false);
    cumulantsMat = cell2mat(cumulants);

    for row = 1:rows
        row_r = 2 * rows + row;
        for i = 1:NFeatures
            sample_data(row_r, i) = cumulantsMat(row, i);
        end
        sample_data(row_r, NFeatures + 1) = 16;
    end

    % --- 64QAM ---
    data = randi([0 1], rows, 6 * L);
    [data1] = data';
    data_cell = mat2cell(data1, 6 * L, ones(1, rows));
    signalData = cellfun(@(x) qammod(x, 64, 'InputType', 'bit', 'UnitAveragePower', true), data_cell, 'UniformOutput', false);
    signalData1 = cell2mat(signalData);
    signalData2 = mat2cell(signalData1', ones(1, rows), L);

    cumulants = cellfun(@(x) func_get_cumulants(x), signalData2, 'UniformOutput', false);
    cumulantsMat = cell2mat(cumulants);

    for row = 1:rows
        row_r = 3 * rows + row;
        for i = 1:NFeatures
            sample_data(row_r, i) = cumulantsMat(row, i);
        end
        sample_data(row_r, NFeatures + 1) = 64;
    end

    trainFilename = [folderName, '\sample.dat'];
    dlmwrite(trainFilename, sample_data, 'delimiter', '\t', 'newline', 'pc');
    disp(['[L=', num2str(L), '] sample.dat saved to ', trainFilename]);

    %% ===== 生成 BPSK 测试数据 =====
    test_rows = 1000;
    SNR_BPSK = [-4:2:10];
    for s = 1:length(SNR_BPSK)
        snr = SNR_BPSK(s);
        test_data = zeros(test_rows, NFeatures);

        data = randi([0 1], test_rows, L);
        [data1] = data';
        data_cell = mat2cell(data1, L, ones(1, test_rows));
        signalData = cellfun(@(x) BPSKModulator(x), data_cell, 'UniformOutput', false);
        signalDataMat = cell2mat(signalData);
        dataMod = mat2cell(signalDataMat', ones(1, test_rows), L);

        dataRx = cellfun(@(x) awgn(x, snr), dataMod, 'UniformOutput', false);

        cumulants = cellfun(@(x) func_get_cumulants(x), dataRx, 'UniformOutput', false);
        cumulantsMat = cell2mat(cumulants);

        for row = 1:test_rows
            for i = 1:NFeatures
                test_data(row, i) = cumulantsMat(row, i);
            end
        end

        testFilename = [folderName, '\testBPSK-', num2str(snr), '.dat'];
        dlmwrite(testFilename, test_data, 'delimiter', '\t', 'newline', 'pc');
    end
    disp(['[L=', num2str(L), '] BPSK test data saved']);

    %% ===== 生成 QPSK 测试数据 =====
    SNR_QPSK = [-4:2:10];
    for s = 1:length(SNR_QPSK)
        snr = SNR_QPSK(s);
        test_data = zeros(test_rows, NFeatures);

        data = randi([0 1], test_rows, 2 * L);
        [data1] = data';
        data_cell = mat2cell(data1, 2 * L, ones(1, test_rows));
        signalData = cellfun(@(x) QPSKModulator(x), data_cell, 'UniformOutput', false);
        signalDataMat = cell2mat(signalData);
        dataMod = mat2cell(signalDataMat', ones(1, test_rows), L);

        dataRx = cellfun(@(x) awgn(x, snr), dataMod, 'UniformOutput', false);

        cumulants = cellfun(@(x) func_get_cumulants(x), dataRx, 'UniformOutput', false);
        cumulantsMat = cell2mat(cumulants);

        for row = 1:test_rows
            for i = 1:NFeatures
                test_data(row, i) = cumulantsMat(row, i);
            end
        end

        testFilename = [folderName, '\testQPSK-', num2str(snr), '.dat'];
        dlmwrite(testFilename, test_data, 'delimiter', '\t', 'newline', 'pc');
    end
    disp(['[L=', num2str(L), '] QPSK test data saved']);

    %% ===== 生成 16QAM 测试数据 =====
    SNR_16QAM = [0:5:40];
    for s = 1:length(SNR_16QAM)
        snr = SNR_16QAM(s);
        test_data = zeros(test_rows, NFeatures);

        data = randi([0 1], test_rows, 4 * L);
        [data1] = data';
        data_cell = mat2cell(data1, 4 * L, ones(1, test_rows));
        signalData = cellfun(@(x) qammod(x, 16, 'InputType', 'bit', 'UnitAveragePower', true), data_cell, 'UniformOutput', false);
        signalDataMat = cell2mat(signalData);
        dataMod = mat2cell(signalDataMat', ones(1, test_rows), L);

        dataRx = cellfun(@(x) awgn(x, snr), dataMod, 'UniformOutput', false);

        cumulants = cellfun(@(x) func_get_cumulants(x), dataRx, 'UniformOutput', false);
        cumulantsMat = cell2mat(cumulants);

        for row = 1:test_rows
            for i = 1:NFeatures
                test_data(row, i) = cumulantsMat(row, i);
            end
        end

        testFilename = [folderName, '\test16QAM-', num2str(snr), '.dat'];
        dlmwrite(testFilename, test_data, 'delimiter', '\t', 'newline', 'pc');
    end
    disp(['[L=', num2str(L), '] 16QAM test data saved']);

    disp(['===== L=', num2str(L), ' done =====']);
end

disp('All done.');
