(function (global) {
    'use strict';

    var GoldMath = global.GoldMath;

    function goldCalculator() {
        return {
            goldRates: [],
            years: [],
            sourceYear: '',
            targetYear: '',
            amount: '',
            result: null,
            multiplier: 0,
            error: '',

            init: async function () {
                try {
                    var response = await fetch('gold-rate.json');
                    this.goldRates = await response.json();
                    this.years = GoldMath.sortedYears(this.goldRates);
                } catch (err) {
                    this.error = 'Failed to load gold rate data. Please ensure gold-rate.json is available.';
                    console.error(err);
                }
            },

            getPrice: function (year) {
                return GoldMath.formatPriceDisplay(year, this.goldRates);
            },

            calculate: function () {
                this.error = '';
                this.result = null;
                this.multiplier = 0;

                if (!this.sourceYear || !this.targetYear || !this.amount) {
                    return;
                }

                var out = GoldMath.computeConversion(
                    this.amount,
                    this.sourceYear,
                    this.targetYear,
                    this.goldRates
                );

                if (!out.ok) {
                    if (out.error) this.error = out.error;
                    return;
                }

                this.result = out.result;
                this.multiplier = out.multiplier;
            },

            formatNumber: function (num) {
                return GoldMath.formatNumber(num);
            }
        };
    }

    global.goldCalculator = goldCalculator;
})(typeof window !== 'undefined' ? window : globalThis);
