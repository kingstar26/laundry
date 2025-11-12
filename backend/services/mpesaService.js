const axios = require('axios');
require('dotenv').config();

class MpesaService {
  constructor() {
    this.accessToken = null;
    this.tokenExpiresAt = null;
  }

  /**
   * Get OAuth2 access token from Safaricom
   */
  async getAccessToken() {
    // Return cached token if still valid
    if (this.accessToken && this.tokenExpiresAt && Date.now() < this.tokenExpiresAt) {
      return this.accessToken;
    }

    try {
      const auth = Buffer.from(
        `${process.env.MPESA_CONSUMER_KEY}:${process.env.MPESA_CONSUMER_SECRET}`
      ).toString('base64');

      const response = await axios.get(
        `${process.env.MPESA_BASE_URL}/oauth/v1/generate?grant_type=client_credentials`,
        {
          headers: {
            Authorization: `Basic ${auth}`,
            'Content-Type': 'application/json',
          },
        }
      );

      this.accessToken = response.data.access_token;
      // Token expires in 3600 seconds, cache for 3500 seconds
      this.tokenExpiresAt = Date.now() + 3500 * 1000;

      return this.accessToken;
    } catch (error) {
      console.error('Error getting M-Pesa access token:', error.response?.data || error.message);
      throw new Error('Failed to get M-Pesa access token');
    }
  }

  /**
   * Initiate STK Push to customer's phone
   */
  async initiateSTKPush({
    phoneNumber,
    amount,
    orderId,
    accountReference,
    transactionDescription,
  }) {
    try {
      const token = await this.getAccessToken();

      // Format phone: ensure it starts with 254 (country code)
      const formattedPhone = phoneNumber.startsWith('+')
        ? phoneNumber.substring(1)
        : phoneNumber.startsWith('0')
        ? '254' + phoneNumber.substring(1)
        : '254' + phoneNumber;

      // Generate timestamp
      const timestamp = new Date()
        .toISOString()
        .replace(/[^0-9]/g, '')
        .slice(0, -3);

      // Generate password: base64(shortcode + passkey + timestamp)
      const password = Buffer.from(
        process.env.MPESA_BUSINESS_SHORTCODE + process.env.MPESA_PASSKEY + timestamp
      ).toString('base64');

      const payload = {
        BusinessShortCode: process.env.MPESA_BUSINESS_SHORTCODE,
        Password: password,
        Timestamp: timestamp,
        TransactionType: 'CustomerPayBillOnline',
        Amount: Math.floor(amount), // Amount must be integer
        PartyA: formattedPhone,
        PartyB: process.env.MPESA_BUSINESS_SHORTCODE,
        PhoneNumber: formattedPhone,
        CallBackURL: process.env.STK_PUSH_CALLBACK_URL,
        AccountReference: accountReference || `Order-${orderId}`,
        TransactionDesc: transactionDescription || 'SnowShine Laundry Payment',
      };

      console.log('Initiating STK Push with payload:', {
        ...payload,
        Password: '***',
      });

      const response = await axios.post(
        `${process.env.MPESA_BASE_URL}/mpesa/stkpush/v1/processrequest`,
        payload,
        {
          headers: {
            Authorization: `Bearer ${token}`,
            'Content-Type': 'application/json',
          },
        }
      );

      console.log('STK Push initiated:', response.data);

      return {
        success: true,
        checkoutRequestId: response.data.CheckoutRequestID,
        responseCode: response.data.ResponseCode,
        message: response.data.ResponseDescription,
        transactionId: orderId,
      };
    } catch (error) {
      console.error(
        'Error initiating STK Push:',
        error.response?.data || error.message
      );
      throw new Error(
        error.response?.data?.errorMessage ||
          'Failed to initiate M-Pesa payment'
      );
    }
  }

  /**
   * Query STK Push transaction status
   */
  async querySTKPushStatus(checkoutRequestId) {
    try {
      const token = await this.getAccessToken();

      const timestamp = new Date()
        .toISOString()
        .replace(/[^0-9]/g, '')
        .slice(0, -3);

      const password = Buffer.from(
        process.env.MPESA_BUSINESS_SHORTCODE + process.env.MPESA_PASSKEY + timestamp
      ).toString('base64');

      const payload = {
        BusinessShortCode: process.env.MPESA_BUSINESS_SHORTCODE,
        Password: password,
        Timestamp: timestamp,
        CheckoutRequestID: checkoutRequestId,
      };

      const response = await axios.post(
        `${process.env.MPESA_BASE_URL}/mpesa/stkpushquery/v1/query`,
        payload,
        {
          headers: {
            Authorization: `Bearer ${token}`,
            'Content-Type': 'application/json',
          },
        }
      );

      return {
        success: true,
        resultCode: response.data.ResultCode,
        resultDescription: response.data.ResultDesc,
        message: response.data.ResultDescription,
      };
    } catch (error) {
      console.error(
        'Error querying STK Push status:',
        error.response?.data || error.message
      );
      throw new Error('Failed to query payment status');
    }
  }
}

module.exports = new MpesaService();
