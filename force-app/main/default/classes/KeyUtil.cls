public  class KeyUtil {
    public static String key(Date d, Id p, String f) {
        return String.valueOf(d) + '|' + String.valueOf(p) + '|' + String.valueOf(f);
    }
}