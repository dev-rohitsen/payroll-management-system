<?php

class D1Result {
    private $rows = [];
    private $index = 0;
    public $num_rows = 0;

    public function __construct(array $rows) {
        $this->rows = array_values($rows);
        $this->num_rows = count($this->rows);
    }

    public function fetch_assoc() {
        if ($this->index >= $this->num_rows) {
            return null;
        }
        return $this->rows[$this->index++];
    }

    public function fetch_array() {
        $assoc = $this->fetch_assoc();
        if ($assoc === null) {
            return null;
        }
        return array_merge(array_values($assoc), $assoc);
    }

    public function free() {
        $this->rows = [];
        $this->index = 0;
        $this->num_rows = 0;
    }
}

class D1Client {
    private $accountId;
    private $databaseId;
    private $apiToken;
    public $error = '';
    public $insert_id = 0;
    public $affected_rows = 0;

    public function __construct($accountId, $databaseId, $apiToken) {
        $this->accountId = $accountId;
        $this->databaseId = $databaseId;
        $this->apiToken = $apiToken;
    }

    public function real_escape_string($value) {
        $str = str_replace("\0", '', (string)$value);
        return str_replace("'", "''", $str);
    }

    public function query($sql) {
        $this->error = '';
        $this->insert_id = 0;
        $this->affected_rows = 0;

        $url = "https://api.cloudflare.com/client/v4/accounts/{$this->accountId}/d1/database/{$this->databaseId}/query";
        $payload = json_encode(['sql' => $sql]);

        $ch = curl_init($url);
        curl_setopt_array($ch, [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_POST => true,
            CURLOPT_POSTFIELDS => $payload,
            CURLOPT_HTTPHEADER => [
                "Authorization: Bearer {$this->apiToken}",
                "Content-Type: application/json"
            ],
            CURLOPT_TIMEOUT => 30,
        ]);

        $response = curl_exec($ch);
        $curlError = curl_error($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);

        if ($response === false || $curlError) {
            $this->error = "D1 HTTP Error: " . $curlError;
            return false;
        }

        $data = json_decode($response, true);
        if (!is_array($data) || empty($data['success']) || $httpCode >= 400) {
            $errMsg = 'Unknown D1 error';
            if (!empty($data['errors'][0]['message'])) {
                $errMsg = $data['errors'][0]['message'];
            }
            $this->error = $errMsg;
            return false;
        }

        $firstResult = $data['result'][0] ?? [];
        if (isset($firstResult['meta']['last_row_id'])) {
            $this->insert_id = (int)$firstResult['meta']['last_row_id'];
        }
        if (isset($firstResult['meta']['changes'])) {
            $this->affected_rows = (int)$firstResult['meta']['changes'];
        }

        $trimmed = ltrim($sql);
        if (preg_match('/^(SELECT|PRAGMA|WITH|EXPLAIN)\b/i', $trimmed)) {
            $rows = $firstResult['results'] ?? [];
            return new D1Result($rows);
        }

        return true;
    }

    public function close() {
        return true;
    }
}

class DBConnection {
    protected $db;

    function __construct() {
        $accountId  = getenv('CF_ACCOUNT_ID') ?: 'f8fcd50e9943a75283fb7cd69d0b7c30';
        $databaseId = getenv('CF_D1_DATABASE_ID') ?: '64f7ba71-0f68-47ae-ad0e-bfaf0b6cd2f1';
        $apiToken   = getenv('CF_API_TOKEN') ?: '';

        if (empty($apiToken)) {
            die("Database Connection Error: CF_API_TOKEN environment variable is not set.");
        }

        $this->db = new D1Client($accountId, $databaseId, $apiToken);
        if (!$this->db) {
            die("Database Connection Error.");
        }
    }

    function connection() {
        return $this->db;
    }

    public function __get($name) {
        if ($name === 'error' && $this->db) {
            return $this->db->error;
        }
        return null;
    }

    function __destruct() {
        if ($this->db) {
            $this->db->close();
        }
    }
}

$db_connection = new DBConnection();
$conn = $db_connection->connection();
