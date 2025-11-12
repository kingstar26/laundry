const express = require('express');
const mpesaService = require('../services/mpesaService');

const router = express.Router();

// In-memory store for payment transactions (in production, use a database)
const paymentTransactions = {};

/**
 * POST /api/payment/initiate-stk-push
 * Initiate M-Pesa STK Push
 */
router.post('/initiate-stk-push', async (req, res) => {
  try {
    const { phoneNumber, amount, orderId, accountReference, transactionDescription } = req.body;

    // Validate input
    if (!phoneNumber || !amount || !orderId) {
      return res.status(400).json({
        success: false,
        error: 'Missing required fields: phoneNumber, amount, orderId',
      });
    }

    if (amount <= 0) {
      return res.status(400).json({
        success: false,
        error: 'Amount must be greater than 0',
      });
    }

    // Initiate STK Push
    // Support a mock mode for local UI testing without real Safaricom calls.
    // Set MPESA_MOCK=true in .env to enable.
    let result;
    if (process.env.MPESA_MOCK === 'true') {
      console.log('MPESA_MOCK enabled — returning simulated STK Push response for', orderId);
      // Simulated successful response
      result = {
        success: true,
        checkoutRequestId: `MOCK_${Date.now()}`,
        responseCode: '0',
        message: 'Mock: Success. Request accepted for processing',
        transactionId: orderId,
      };
    } else {
      result = await mpesaService.initiateSTKPush({
        phoneNumber,
        amount,
        orderId,
        accountReference,
        transactionDescription,
      });
    }

    // Store transaction record
    paymentTransactions[orderId] = {
      orderId,
      phoneNumber,
      amount,
      checkoutRequestId: result.checkoutRequestId,
      status: 'initiated',
      createdAt: new Date(),
      updatedAt: new Date(),
    };

    res.status(200).json({
      success: true,
      data: result,
    });
  } catch (error) {
    console.error('Error in initiate-stk-push:', error.message);
    res.status(500).json({
      success: false,
      error: error.message,
    });
  }
});

/**
 * GET /api/payment/status/:orderId
 * Check payment status
 */
router.get('/status/:orderId', async (req, res) => {
  try {
    const { orderId } = req.params;
    const transaction = paymentTransactions[orderId];

    if (!transaction) {
      return res.status(404).json({
        success: false,
        error: 'Transaction not found',
      });
    }

    // Optionally query M-Pesa for latest status
    if (transaction.checkoutRequestId) {
      try {
        const status = await mpesaService.querySTKPushStatus(transaction.checkoutRequestId);
        transaction.queryStatus = status;
      } catch (e) {
        console.warn('Could not query M-Pesa status:', e.message);
      }
    }

    res.status(200).json({
      success: true,
      data: transaction,
    });
  } catch (error) {
    console.error('Error in payment status:', error.message);
    res.status(500).json({
      success: false,
      error: error.message,
    });
  }
});

/**
 * POST /api/payment/callback
 * M-Pesa STK Push Callback
 * This endpoint is called by Safaricom after user completes/cancels payment
 */
router.post('/callback', (req, res) => {
  try {
    const { Body } = req.body;

    console.log('M-Pesa Callback received:', JSON.stringify(Body, null, 2));

    if (!Body || !Body.stkCallback) {
      return res.status(400).json({
        success: false,
        error: 'Invalid callback format',
      });
    }

    const { stkCallback } = Body;
    const { CheckoutRequestID, ResultCode, ResultDesc, CallbackMetadata } = stkCallback;

    // Update transaction status
    const transaction = Object.values(paymentTransactions).find(
      (t) => t.checkoutRequestId === CheckoutRequestID
    );

    if (transaction) {
      transaction.status = ResultCode === 0 ? 'completed' : 'failed';
      transaction.resultCode = ResultCode;
      transaction.resultDescription = ResultDesc;
      transaction.updatedAt = new Date();

      // If successful, extract amount and receipt
      if (ResultCode === 0 && CallbackMetadata) {
        const metadata = CallbackMetadata.Item.reduce((acc, item) => {
          acc[item.Name] = item.Value;
          return acc;
        }, {});

        transaction.mpesaReceiptNumber = metadata.MpesaReceiptNumber;
        transaction.transactionAmount = metadata.Amount;
        transaction.transactionDate = metadata.TransactionDate;
        transaction.phoneNumber = metadata.PhoneNumber;
      }

      console.log('Transaction updated:', transaction);
    }

    // Always return success to Safaricom (acknowledgement)
    res.status(200).json({
      success: true,
      message: 'Callback received',
    });
  } catch (error) {
    console.error('Error processing callback:', error.message);
    // Still return 200 to acknowledge receipt
    res.status(200).json({
      success: false,
      message: 'Callback processed with error (acknowledged)',
    });
  }
});

/**
 * POST /api/payment/timeout
 * M-Pesa Timeout Callback
 * This endpoint is called if the user does not complete the STK prompt in time
 */
router.post('/timeout', (req, res) => {
  try {
    const { Body } = req.body;

    console.log('M-Pesa Timeout received:', JSON.stringify(Body, null, 2));

    if (!Body || !Body.stkCallback) {
      return res.status(400).json({ success: false });
    }

    const { CheckoutRequestID, ResultDesc } = Body.stkCallback;

    // Mark transaction as timed out
    const transaction = Object.values(paymentTransactions).find(
      (t) => t.checkoutRequestId === CheckoutRequestID
    );

    if (transaction) {
      transaction.status = 'timeout';
      transaction.resultDescription = ResultDesc || 'User did not enter PIN in time';
      transaction.updatedAt = new Date();
    }

    res.status(200).json({ success: true });
  } catch (error) {
    console.error('Error processing timeout:', error.message);
    res.status(200).json({ success: false });
  }
});

/**
 * GET /api/payment/transactions
 * List all transactions (for testing/admin)
 */
router.get('/transactions', (req, res) => {
  res.status(200).json({
    success: true,
    data: Object.values(paymentTransactions),
  });
});

module.exports = router;
