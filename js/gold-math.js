/**
 * Pure helpers for gold-based rupee conversion (no DOM / Alpine).
 */
(function (global) {
    'use strict';

    function parseYearKey(year) {
        return year === '' || year === null || year === undefined ? null : String(year);
    }

    function findRate(goldRates, yearKey) {
        if (!yearKey) return null;
        return goldRates.find(function (r) { return String(r.year) === yearKey; }) || null;
    }

    /**
     * @param {number} amountValue
     * @param {string} sourceYearKey
     * @param {string} targetYearKey
     * @param {Array<{ year: string|number, price: string|number }>} goldRates
     * @returns {{ ok: true, result: number, multiplier: number } | { ok: false, error: string }}
     */
    function computeConversion(amountValue, sourceYearKey, targetYearKey, goldRates) {
        var s = parseYearKey(sourceYearKey);
        var t = parseYearKey(targetYearKey);

        if (!s || !t) {
            return { ok: false, error: '' };
        }

        if (amountValue === '' || amountValue === null || amountValue === undefined) {
            return { ok: false, error: '' };
        }

        if (s === t) {
            return {
                ok: true,
                result: parseFloat(amountValue),
                multiplier: 1
            };
        }

        var sourceRate = findRate(goldRates, s);
        var targetRate = findRate(goldRates, t);

        if (!sourceRate || !targetRate) {
            return { ok: false, error: 'Gold rate data not available for selected years.' };
        }

        var sourcePrice = parseFloat(sourceRate.price);
        var targetPrice = parseFloat(targetRate.price);
        var amt = parseFloat(amountValue);

        if (isNaN(amt) || amt < 0) {
            return { ok: false, error: 'Please enter a valid amount.' };
        }

        if (sourcePrice === 0) {
            return { ok: false, error: 'Source year gold price is invalid.' };
        }

        var goldUnits = amt / sourcePrice;
        return {
            ok: true,
            result: goldUnits * targetPrice,
            multiplier: targetPrice / sourcePrice
        };
    }

    function sortedYears(goldRates) {
        return goldRates.map(function (rate) { return rate.year; }).sort(function (a, b) {
            return Number(a) - Number(b);
        });
    }

    function formatPriceDisplay(year, goldRates) {
        if (!year) return '0';
        var rate = findRate(goldRates, String(year));
        if (!rate) return '0';
        return parseFloat(rate.price).toLocaleString('en-IN', {
            minimumFractionDigits: 2,
            maximumFractionDigits: 2
        });
    }

    function formatNumber(num) {
        if (num === null || num === undefined) return '0.00';
        return parseFloat(num).toLocaleString('en-IN', {
            minimumFractionDigits: 2,
            maximumFractionDigits: 2
        });
    }

    global.GoldMath = {
        computeConversion: computeConversion,
        sortedYears: sortedYears,
        formatPriceDisplay: formatPriceDisplay,
        formatNumber: formatNumber
    };
})(typeof window !== 'undefined' ? window : globalThis);
