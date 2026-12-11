#include <jni.h>

#include <cctype>
#include <cmath>
#include <cstdlib>
#include <stdexcept>
#include <string>

namespace {

constexpr double kPi = 3.14159265358979323846;

class ExpressionParser {
 public:
  ExpressionParser(const std::string& expression, bool degree_mode)
      : expression_(expression), degree_mode_(degree_mode) {}

  double parse() {
    const double result = parseExpression();
    skipWhitespace();
    if (position_ != expression_.size()) {
      throw std::runtime_error("Unexpected input");
    }
    if (!std::isfinite(result)) {
      throw std::runtime_error("Result is outside the real number range");
    }
    return result;
  }

 private:
  const std::string& expression_;
  bool degree_mode_;
  size_t position_ = 0;

  void skipWhitespace() {
    while (position_ < expression_.size() &&
           std::isspace(static_cast<unsigned char>(expression_[position_]))) {
      ++position_;
    }
  }

  bool consume(char token) {
    skipWhitespace();
    if (position_ < expression_.size() && expression_[position_] == token) {
      ++position_;
      return true;
    }
    return false;
  }

  double parseExpression() {
    double value = parseTerm();
    while (true) {
      if (consume('+')) {
        value += parseTerm();
      } else if (consume('-')) {
        value -= parseTerm();
      } else {
        return value;
      }
    }
  }

  double parseTerm() {
    double value = parseUnary();
    while (true) {
      if (consume('*')) {
        value *= parseUnary();
      } else if (consume('/')) {
        const double divisor = parseUnary();
        if (divisor == 0) {
          throw std::runtime_error("Cannot divide by zero");
        }
        value /= divisor;
      } else {
        return value;
      }
    }
  }

  double parseUnary() {
    if (consume('+')) return parseUnary();
    if (consume('-')) return -parseUnary();
    return parsePower();
  }

  double parsePower() {
    const double base = parsePostfix();
    if (consume('^')) {
      return std::pow(base, parseUnary());
    }
    return base;
  }

  double parsePostfix() {
    double value = parsePrimary();
    while (consume('!')) {
      if (value < 0 || value > 170 || std::floor(value) != value) {
        throw std::runtime_error("Factorial requires an integer from 0 to 170");
      }
      double factorial = 1;
      for (int factor = 2; factor <= static_cast<int>(value); ++factor) {
        factorial *= factor;
      }
      value = factorial;
    }
    return value;
  }

  double parsePrimary() {
    skipWhitespace();
    if (consume('(')) {
      const double value = parseExpression();
      if (!consume(')')) {
        throw std::runtime_error("Missing closing parenthesis");
      }
      return value;
    }

    if (position_ >= expression_.size()) {
      throw std::runtime_error("Expected a number or function");
    }

    const char current = expression_[position_];
    if (std::isdigit(static_cast<unsigned char>(current)) || current == '.') {
      char* end = nullptr;
      const char* start = expression_.c_str() + position_;
      const double value = std::strtod(start, &end);
      if (end == start) {
        throw std::runtime_error("Invalid number");
      }
      position_ += static_cast<size_t>(end - start);
      return value;
    }

    if (std::isalpha(static_cast<unsigned char>(current))) {
      const std::string name = parseIdentifier();
      if (name == "pi") return kPi;
      if (name == "e") return std::exp(1.0);
      if (!consume('(')) {
        throw std::runtime_error("Expected an opening parenthesis");
      }
      const double argument = parseExpression();
      if (!consume(')')) {
        throw std::runtime_error("Missing closing parenthesis");
      }
      return applyFunction(name, argument);
    }

    throw std::runtime_error("Expected a number or function");
  }

  std::string parseIdentifier() {
    const size_t start = position_;
    while (position_ < expression_.size() &&
           std::isalpha(static_cast<unsigned char>(expression_[position_]))) {
      ++position_;
    }
    return expression_.substr(start, position_ - start);
  }

  double applyFunction(const std::string& name, double value) const {
    const double radians = degree_mode_ ? value * kPi / 180.0 : value;
    if (name == "sin") return std::sin(radians);
    if (name == "cos") return std::cos(radians);
    if (name == "tan") return std::tan(radians);
    if (name == "asin" || name == "acos" || name == "atan") {
      double result;
      if (name == "asin") {
        if (value < -1 || value > 1) {
          throw std::runtime_error("Inverse sine requires a value from -1 to 1");
        }
        result = std::asin(value);
      } else if (name == "acos") {
        if (value < -1 || value > 1) {
          throw std::runtime_error("Inverse cosine requires a value from -1 to 1");
        }
        result = std::acos(value);
      } else {
        result = std::atan(value);
      }
      return degree_mode_ ? result * 180.0 / kPi : result;
    }
    if (name == "sqrt") {
      if (value < 0) throw std::runtime_error("Square root requires a nonnegative value");
      return std::sqrt(value);
    }
    if (name == "cbrt") return std::cbrt(value);
    if (name == "ln") {
      if (value <= 0) throw std::runtime_error("Natural logarithm requires a positive value");
      return std::log(value);
    }
    if (name == "log") {
      if (value <= 0) throw std::runtime_error("Logarithm requires a positive value");
      return std::log10(value);
    }
    if (name == "abs") return std::abs(value);
    throw std::runtime_error("Unknown function");
  }
};

void throwJavaException(JNIEnv* env, const char* message) {
  jclass exception_class = env->FindClass("java/lang/IllegalArgumentException");
  if (exception_class != nullptr) {
    env->ThrowNew(exception_class, message);
  }
}

}  // namespace

extern "C" JNIEXPORT jdouble JNICALL
Java_com_dustn06_basiccalculator_MainActivity_calculateNative(
    JNIEnv* env, jobject /* activity */, jstring expression,
    jboolean degree_mode) {
  if (expression == nullptr) {
    throwJavaException(env, "Expression is empty");
    return 0;
  }

  const char* chars = env->GetStringUTFChars(expression, nullptr);
  if (chars == nullptr) return 0;
  const std::string input(chars);
  env->ReleaseStringUTFChars(expression, chars);

  try {
    return ExpressionParser(input, degree_mode == JNI_TRUE).parse();
  } catch (const std::exception& error) {
    throwJavaException(env, error.what());
    return 0;
  }
}
