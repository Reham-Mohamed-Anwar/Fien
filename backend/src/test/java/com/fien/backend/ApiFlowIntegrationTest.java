package com.fien.backend;

import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.*;

import com.fien.backend.admin.Report;
import com.fien.backend.admin.ReportRepository;
import com.fien.backend.category.Category;
import com.fien.backend.category.CategoryRepository;
import com.fien.backend.location.Location;
import com.fien.backend.location.LocationRepository;
import com.fien.backend.post.Post;
import com.fien.backend.post.PostRepository;
import com.fien.backend.post.PostStatus;
import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;
import com.jayway.jsonpath.JsonPath;

import java.net.CookieManager;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.core.env.Environment;
import org.springframework.jdbc.core.JdbcTemplate;

/**
 * Runs the real API over HTTP with real sessions and CSRF on an in-memory
 * database, with two users signed in at the same time.
 */
@SpringBootTest(
        webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
        properties = {
            "spring.datasource.url=jdbc:h2:mem:apiflowdb;DB_CLOSE_DELAY=-1",
            "spring.datasource.driver-class-name=org.h2.Driver",
            "spring.datasource.username=sa",
            "spring.datasource.password=",
            "spring.jpa.hibernate.ddl-auto=create-drop",
            "spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.H2Dialect",
            "spring.flyway.enabled=false"
        })
class ApiFlowIntegrationTest {

    @Autowired
    private Environment environment;

    @Autowired
    private CategoryRepository categoryRepository;

    @Autowired
    private LocationRepository locationRepository;

    @Autowired
    private PostRepository postRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ReportRepository reportRepository;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private Client alice;
    private Client bob;

    /** One signed-in user with their own cookies. */
    private class Client {

        private final HttpClient http = HttpClient.newBuilder()
                .cookieHandler(new CookieManager())
                .build();

        private long userId;

        String send(String method, String path, String body, int expected)
                throws Exception {

            HttpRequest.Builder request = HttpRequest.newBuilder(uri(path))
                    .header("Content-Type", "application/json");

            if (!method.equals("GET")) {
                String csrf = get("/api/auth/csrf");
                String cookie = ((CookieManager) http.cookieHandler().get())
                        .getCookieStore().getCookies().stream()
                        .filter(c -> c.getName().equals("XSRF-TOKEN"))
                        .findFirst().orElseThrow().getValue();
                request.header(JsonPath.read(csrf, "$.headerName"), cookie);
            }

            HttpResponse<String> response = http.send(
                    request.method(method, body == null
                            ? HttpRequest.BodyPublishers.noBody()
                            : HttpRequest.BodyPublishers.ofString(body))
                            .build(),
                    HttpResponse.BodyHandlers.ofString());

            assertEquals(expected, response.statusCode(),
                    method + " " + path + " -> " + response.body());
            return response.body();
        }

        String get(String path) throws Exception {
            return send("GET", path, null, 200);
        }

        String post(String path, String body) throws Exception {
            return send("POST", path, body, 200);
        }

        long openChatWith(Client other) throws Exception {
            return number(post("/api/chat/conversations/with/"
                    + other.userId, null), "$.id");
        }

        void sendMessage(long conversationId, String content)
                throws Exception {
            send("POST", "/api/chat/messages",
                    "{\"conversationId\":%d,\"content\":\"%s\"}"
                            .formatted(conversationId, content), 200);
        }

        String conversations() throws Exception {
            return get("/api/chat/conversations");
        }

        List<String> messages(long conversationId) throws Exception {
            return JsonPath.read(get("/api/chat/conversations/"
                    + conversationId + "/messages"), "$[*].content");
        }

        long createPost(String type) throws Exception {
            return createPost(type, categoryId);
        }

        long createPost(String type, long category) throws Exception {
            return number(send("POST", "/api/posts",
                    postBody(type, category, "null"), 201), "$.postId");
        }

        /** The match in this user's latest AI_MATCH notification. */
        long latestMatch() throws Exception {
            List<Number> ids = JsonPath.read(
                    get("/api/notifications/" + userId),
                    "$[?(@.type == 'AI_MATCH')].matchId");
            return ids.get(0).longValue();
        }

        void respond(long matchId, String response, int expected)
                throws Exception {
            send("POST", "/api/matches/" + matchId + "/respond",
                    "{\"response\":\"" + response + "\"}", expected);
        }

        String match(long matchId) throws Exception {
            return get("/api/matches/" + matchId);
        }

        String status(long postId) throws Exception {
            return JsonPath.read(get("/api/posts/" + postId), "$.status");
        }

        boolean canBrowse(long postId) throws Exception {
            List<Number> ids = JsonPath.read(get("/api/posts"), "$[*].postId");
            return ids.stream().anyMatch(id -> id.longValue() == postId);
        }
    }

    private long categoryId;
    private long locationId;

    private URI uri(String path) {
        return URI.create("http://localhost:"
                + environment.getProperty("local.server.port") + path);
    }

    private String postBody(String type, long category, String image) {
        return """
                {"type":"%s","title":"Black leather wallet",
                 "description":"Black leather wallet with cards",
                 "postDate":"%s","categoryId":%d,"locationId":%d,
                 "imageReference":%s}
                """.formatted(type, LocalDate.now(), category, locationId,
                image);
    }

    private long category(String name, boolean sensitive) {
        return categoryRepository.findByCategoryNameIgnoreCase(name)
                .orElseGet(() -> {
                    Category category = new Category();
                    category.setCategoryName(name);
                    category.setSensitive(sensitive);
                    return categoryRepository.save(category);
                })
                .getCategoryId();
    }

    private static List<String> actions(String match) {
        return JsonPath.read(match, "$.availableActions");
    }

    private static long number(String json, String path) {
        return ((Number) JsonPath.read(json, path)).longValue();
    }

    private static int size(String json) {
        return ((List<?>) JsonPath.read(json, "$")).size();
    }

    private Client signIn(String name) throws Exception {
        Client client = new Client();
        String email = name + "-" + UUID.randomUUID() + "@example.com";

        client.send("POST", "/api/auth/register", """
                {"userName":"%s","email":"%s","password":"test-password1",
                 "phoneNum":"","dateOfBirth":"2000-01-01",
                 "governorate":"Cairo"}
                """.formatted(name, email), 201);
        client.post("/api/auth/login",
                "{\"email\":\"%s\",\"password\":\"test-password1\"}"
                        .formatted(email));
        client.userId = number(client.get("/api/auth/profile"), "$.userId");
        return client;
    }

    @BeforeEach
    void setUp() throws Exception {
        Category category = new Category();
        category.setCategoryName("Bags " + UUID.randomUUID());
        category.setSensitive(false);
        categoryId = categoryRepository.save(category).getCategoryId();

        Location location = new Location();
        location.setGovernorate("Cairo");
        location.setCity("Nasr City");
        location.setStreet("Main Street");
        locationId = locationRepository.save(location).getId();

        alice = signIn("alice");
        bob = signIn("bob");
    }

    @Test
    void openingAChatFromEitherSideNeverCreatesADuplicate() throws Exception {
        long id = alice.openChatWith(bob);

        assertEquals(id, alice.openChatWith(bob));
        assertEquals(id, bob.openChatWith(alice));
    }

    @Test
    void messageBringsBackAConversationTheRecipientDeleted() throws Exception {
        long id = alice.openChatWith(bob);
        bob.sendMessage(id, "before delete");

        alice.send("DELETE", "/api/chat/conversations/" + id, null, 204);
        assertEquals(0, size(alice.conversations()));
        assertEquals(1, size(bob.conversations()));

        bob.sendMessage(id, "after delete");

        String list = alice.conversations();
        assertEquals(1, size(list));
        assertEquals(id, number(list, "$[0].conversationId"));
        assertEquals(1, number(list, "$[0].unreadCount"));
        assertEquals("after delete", JsonPath.read(list, "$[0].lastMessage"));

        // Alice starts over, Bob keeps the full history, and the reply stays
        // in the same conversation.
        assertEquals(List.of("after delete"), alice.messages(id));
        assertEquals(List.of("before delete", "after delete"),
                bob.messages(id));
        assertEquals(id, alice.openChatWith(bob));
        alice.sendMessage(id, "reply");
        assertEquals(1, size(bob.conversations()));
        assertEquals(List.of("after delete", "reply"), alice.messages(id));
        assertEquals(List.of("before delete", "after delete", "reply"),
                bob.messages(id));

        alice.post("/api/chat/conversations/" + id + "/last-seen", null);
        assertEquals(0, number(alice.conversations(), "$[0].unreadCount"));
    }

    @Test
    void messageBringsBackAConversationTheRecipientHid() throws Exception {
        long id = alice.openChatWith(bob);
        alice.sendMessage(id, "hello");
        bob.send("POST", "/api/chat/conversations/" + id + "/hide", null, 204);
        assertEquals(0, size(bob.conversations()));

        alice.sendMessage(id, "are you there?");

        assertEquals(1, size(bob.conversations()));
        assertEquals(0, size(bob.get("/api/chat/hidden-conversations")));

        // "hello" was never read, but it is not visible or counted any more.
        assertEquals(List.of("are you there?"), bob.messages(id));
        assertEquals(1, number(bob.conversations(), "$[0].unreadCount"));
        assertEquals(List.of("hello", "are you there?"), alice.messages(id));
    }

    @Test
    void bothUsersHaveTheirOwnMessageCutoff() throws Exception {
        long id = alice.openChatWith(bob);
        String chat = "/api/chat/conversations/" + id;
        alice.sendMessage(id, "one");
        alice.send("DELETE", chat, null, 204);
        bob.sendMessage(id, "two");
        bob.send("DELETE", chat, null, 204);
        alice.sendMessage(id, "three");

        assertEquals(List.of("two", "three"), alice.messages(id));
        assertEquals(List.of("three"), bob.messages(id));

        // Deleting again moves the cutoff forward.
        alice.send("DELETE", chat, null, 204);
        assertEquals(id, alice.openChatWith(bob));
        assertEquals(List.of(), alice.messages(id));
        String summary = alice.conversations();
        assertNull(JsonPath.read(summary, "$[0].lastMessage"));
        assertNull(JsonPath.read(summary, "$[0].lastMessageAt"));
    }

    @Test
    void unhidingWithoutANewMessageKeepsTheHistory() throws Exception {
        long id = alice.openChatWith(bob);
        bob.sendMessage(id, "hello");
        String chat = "/api/chat/conversations/" + id;

        alice.send("POST", chat + "/hide", null, 204);
        alice.send("POST", chat + "/unhide", null, 204);

        assertEquals(List.of("hello"), alice.messages(id));
    }

    @Test
    void senderWhoDeletedTheChatReusesItWhenOpeningItAgain() throws Exception {
        long id = alice.openChatWith(bob);
        alice.sendMessage(id, "first");
        alice.send("DELETE", "/api/chat/conversations/" + id, null, 204);
        bob.send("DELETE", "/api/chat/conversations/" + id, null, 204);

        assertEquals(id, alice.openChatWith(bob));
        alice.sendMessage(id, "second");

        assertEquals(id, number(bob.conversations(), "$[0].conversationId"));
        assertEquals(1, size(bob.conversations()));
    }

    /** 0 sent, 1 delivered, 2 seen: the last message as its sender sees it. */
    private int receipt(Client sender, long conversationId) throws Exception {
        List<java.util.Map<String, Object>> messages = JsonPath.read(
                sender.get("/api/chat/conversations/" + conversationId
                        + "/messages"), "$");
        java.util.Map<String, Object> last = messages.get(messages.size() - 1);
        if (last.get("seenAt") != null) {
            assertNotNull(last.get("deliveredAt"));
            return 2;
        }
        return last.get("deliveredAt") != null ? 1 : 0;
    }

    @Test
    void messagesAreSentThenDeliveredThenSeen() throws Exception {
        long id = alice.openChatWith(bob);
        alice.sendMessage(id, "hello");

        // Nothing the sender does counts as the other user's receipt.
        alice.conversations();
        alice.post("/api/chat/conversations/" + id + "/last-seen", null);
        assertEquals(0, receipt(alice, id));

        bob.conversations();
        assertEquals(1, receipt(alice, id));

        bob.post("/api/chat/conversations/" + id + "/last-seen", null);
        assertEquals(2, receipt(alice, id));

        // Editing keeps the receipt, and a new message starts over.
        long message = number(alice.get("/api/chat/conversations/" + id
                + "/messages"), "$[0].id");
        alice.send("PUT", "/api/chat/messages/" + message,
                "{\"content\":\"hello again\"}", 200);
        assertEquals(2, receipt(alice, id));

        alice.sendMessage(id, "second");
        assertEquals(0, receipt(alice, id));
    }

    @Test
    void deletingAChatDoesNotMarkItsMessagesAsSeen() throws Exception {
        long id = alice.openChatWith(bob);
        alice.sendMessage(id, "hello");
        bob.conversations();
        bob.send("DELETE", "/api/chat/conversations/" + id, null, 204);
        assertEquals(1, receipt(alice, id));

        alice.sendMessage(id, "second");
        bob.post("/api/chat/conversations/" + id + "/last-seen", null);
        assertEquals(2, receipt(alice, id));
        // Bob never opened the first one.
        String all = alice.get("/api/chat/conversations/" + id + "/messages");
        assertNull(JsonPath.read(all, "$[0].seenAt"));
    }

    @Test
    void outsidersCannotReadOrWriteAConversation() throws Exception {
        long id = alice.openChatWith(bob);
        Client eve = signIn("eve");

        eve.send("GET", "/api/chat/conversations/" + id + "/messages",
                null, 403);
        eve.send("POST", "/api/chat/messages",
                "{\"conversationId\":%d,\"content\":\"hi\"}".formatted(id),
                403);
    }

    @Test
    void severalUsersLikeTheSamePostOnceEach() throws Exception {
        String like = "/api/posts/" + alice.createPost("LOST") + "/like";

        alice.post(like, null);
        assertEquals(false, JsonPath.read(bob.get(like + "/status"), "$.liked"));
        bob.post(like, null);
        assertEquals(2, number(alice.get(like + "/count"), "$.likesCount"));

        bob.send("POST", like, null, 409);
        assertEquals(2, number(alice.get(like + "/count"), "$.likesCount"));

        bob.send("DELETE", like, null, 204);
        assertEquals(1, number(alice.get(like + "/count"), "$.likesCount"));
        assertEquals(true, JsonPath.read(alice.get(like + "/status"), "$.liked"));
        assertEquals(false, JsonPath.read(bob.get(like + "/status"), "$.liked"));
    }

    @Test
    void matchNotificationPointsToTheOtherUsersPost() throws Exception {
        long lostId = alice.createPost("LOST");
        long foundId = bob.createPost("FOUND");

        String forAlice = alice.get("/api/notifications/" + alice.userId);
        String forBob = bob.get("/api/notifications/" + bob.userId);

        assertEquals("AI_MATCH", JsonPath.read(forAlice, "$[0].type"));
        assertEquals(foundId, number(forAlice, "$[0].postId"));
        assertEquals(lostId, number(forBob, "$[0].postId"));

        String post = alice.get("/api/posts/" + foundId);
        assertEquals(bob.userId, number(post, "$.ownerId"));

        bob.send("GET", "/api/notifications/" + alice.userId, null, 403);
    }

    @Test
    void missingPostIsNotFoundAndDetailsNeedASession() throws Exception {
        long id = alice.createPost("LOST");
        alice.send("DELETE", "/api/posts/" + id, null, 204);

        bob.send("GET", "/api/posts/" + id, null, 404);
        new Client().send("GET", "/api/posts/" + id, null, 403);
    }

    @Test
    void otherCategoryWorksLikeAnyCategoryAndMatchesThemAll()
            throws Exception {
        long other = category("Other", false);

        long lostId = alice.createPost("LOST", other);
        assertEquals("Other", JsonPath.read(
                alice.get("/api/posts/" + lostId), "$.categoryName"));
        assertTrue(bob.canBrowse(lostId));

        // The finder knew the category, the loser did not.
        long foundId = bob.createPost("FOUND");
        assertEquals(foundId, number(
                alice.match(alice.latestMatch()), "$.foundPost.postId"));

        // An existing post can be moved to "Other" and back.
        String url = "/api/posts/" + foundId;
        bob.send("PUT", url, postBody("FOUND", other, "null"), 200);
        assertEquals("Other", JsonPath.read(bob.get(url), "$.categoryName"));
        bob.send("PUT", url, postBody("FOUND", categoryId, "null"), 200);
        assertEquals(categoryId, number(bob.get(url), "$.categoryId"));
    }

    @Test
    void onlyTheOwnerCanEditAPostAndTheChangesAreSaved() throws Exception {
        long id = alice.createPost("LOST");
        String url = "/api/posts/" + id;
        String body = """
                {"title":"Brown wallet","description":"Two cards inside",
                 "postDate":"2026-01-02","categoryId":%d,"locationId":%d,
                 "imageReference":"/uploads/posts/a.jpg"}
                """.formatted(categoryId, locationId);

        bob.send("PUT", url, body, 403);
        assertEquals("Black leather wallet",
                JsonPath.read(alice.get(url), "$.title"));

        alice.send("PUT", url, body, 200);

        String saved = bob.get(url);
        assertEquals("Brown wallet", JsonPath.read(saved, "$.title"));
        assertEquals("Two cards inside",
                JsonPath.read(saved, "$.description"));
        assertEquals("2026-01-02", JsonPath.read(saved, "$.postDate"));
        assertEquals("/uploads/posts/a.jpg",
                JsonPath.read(saved, "$.imageReference"));
        assertEquals("LOST", JsonPath.read(saved, "$.type"));
        assertEquals("PUBLISHED", JsonPath.read(saved, "$.status"));

        alice.send("PUT", url, body.replace("Brown wallet", " "), 400);
        alice.send("PUT", "/api/posts/999999", body, 404);
    }

    @Test
    void sensitivePostsArePublishedImmediatelyButNeverWithAnImage()
            throws Exception {
        long documents = category("Documents", true);
        String image = "\"/uploads/posts/id.jpg\"";
        alice.send("POST", "/api/posts",
                postBody("LOST", documents, image), 409);
        alice.send("POST", "/api/posts",
                postBody("LOST", documents, "null").replace(
                        "Black leather wallet with cards", " "), 409);

        long lostId = alice.createPost("LOST", documents);
        String url = "/api/posts/" + lostId;
        assertEquals("PUBLISHED", alice.status(lostId));
        assertEquals(true, JsonPath.read(bob.get(url), "$.sensitive"));
        assertTrue(bob.canBrowse(lostId));
        assertEquals(1, size(bob.get(
                "/api/users/" + alice.userId + "/posts")));
        alice.send("PUT", url, postBody("LOST", documents, image), 409);

        // It is matched like any other post, and stays published.
        long foundId = bob.createPost("FOUND", documents);
        assertEquals(foundId, number(
                alice.match(alice.latestMatch()), "$.foundPost.postId"));
        assertEquals("PUBLISHED", alice.status(lostId));
        assertEquals("PUBLISHED", bob.status(foundId));
    }

    @Test
    void changingToASensitiveCategoryKeepsThePostPublished() throws Exception {
        long documents = category("Documents", true);
        long id = alice.createPost("LOST");
        String url = "/api/posts/" + id;

        alice.send("PUT", url, postBody("LOST", documents, "null"), 200);
        assertEquals("PUBLISHED", alice.status(id));
        assertTrue(bob.canBrowse(id));
    }

    @Test
    void anOldPendingSensitivePostIsPrivateUntilItsOwnerSavesIt()
            throws Exception {
        long documents = category("Documents", true);
        long id = alice.createPost("LOST", documents);
        Post post = postRepository.findById(id).orElseThrow();
        post.setStatus(PostStatus.PENDING);
        postRepository.save(post);

        assertFalse(bob.canBrowse(id));
        bob.send("GET", "/api/posts/" + id, null, 404);

        alice.send("PUT", "/api/posts/" + id,
                postBody("LOST", documents, "null"), 200);
        assertEquals("PUBLISHED", alice.status(id));
        assertTrue(bob.canBrowse(id));
    }

    @Test
    void messageNotificationPointsToItsConversation() throws Exception {
        long id = alice.openChatWith(bob);
        alice.sendMessage(id, "hello");

        String notifications = bob.get("/api/notifications/" + bob.userId);
        assertEquals("NEW_MESSAGE", JsonPath.read(notifications, "$[0].type"));
        assertEquals(id, number(notifications, "$[0].conversationId"));
        assertEquals(0, size(alice.get(
                "/api/notifications/" + alice.userId)));

        // Everything needed to open it, for its participants only.
        String url = "/api/chat/conversations/" + id;
        assertEquals(id, number(bob.get(url), "$.conversationId"));
        assertEquals(alice.userId, number(bob.get(url), "$.otherUserId"));
        signIn("eve").send("GET", url, null, 403);
        bob.send("GET", "/api/chat/conversations/999999", null, 403);

        // Opening never brings a deleted conversation back.
        bob.send("DELETE", url, null, 204);
        bob.send("GET", url, null, 400);
        assertEquals(0, size(bob.conversations()));
    }

    /** Alice lost it, Bob found it, and both confirm the match. */
    private long confirmedMatch() throws Exception {
        alice.createPost("LOST");
        bob.createPost("FOUND");
        long id = bob.latestMatch();

        assertEquals(List.of("RESPOND_TO_MATCH"), actions(alice.match(id)));
        alice.respond(id, "CONFIRMED", 200);
        assertEquals(List.of(), actions(alice.match(id)));
        assertEquals("CONFIRMED",
                JsonPath.read(bob.match(id), "$.otherResponse"));
        bob.respond(id, "CONFIRMED", 200);
        return id;
    }

    @Test
    void handoverCompletesBothPostsAfterBothSidesConfirm() throws Exception {
        long id = confirmedMatch();
        String url = "/api/matches/" + id + "/handover";
        long lostId = number(alice.match(id), "$.lostPost.postId");
        long foundId = number(alice.match(id), "$.foundPost.postId");
        assertEquals("MATCHED", alice.status(lostId));
        assertEquals("MATCHED", bob.status(foundId));
        assertTrue(alice.canBrowse(foundId));

        // The finder starts; nothing can be confirmed before that.
        assertEquals(List.of(), actions(alice.match(id)));
        assertEquals(List.of("REQUEST_HANDOVER"), actions(bob.match(id)));
        alice.send("POST", url, null, 403);
        alice.send("POST", url + "/confirm", null, 409);

        bob.post(url, null);
        bob.send("POST", url, null, 409);
        bob.send("POST", url + "/confirm", null, 403);
        assertEquals("PENDING",
                JsonPath.read(bob.match(id), "$.handoverStatus"));
        assertEquals(List.of("CONFIRM_RECEIPT", "REJECT_HANDOVER"),
                actions(alice.match(id)));
        assertEquals("MATCHED", alice.status(lostId));
        assertEquals(id, number(alice.get(
                "/api/notifications/" + alice.userId), "$[0].matchId"));

        String done = alice.post(url + "/confirm", null);
        assertEquals("COMPLETED", JsonPath.read(done, "$.handoverStatus"));
        assertNotNull(JsonPath.read(done, "$.handoverCompletedAt"));
        assertEquals(List.of(), actions(done));
        assertEquals("COMPLETED", alice.status(lostId));
        assertEquals("COMPLETED", bob.status(foundId));
        assertFalse(alice.canBrowse(lostId));
        assertFalse(alice.canBrowse(foundId));

        // Finished for good.
        alice.send("POST", url + "/confirm", null, 409);
        alice.send("POST", url + "/reject", null, 409);
        bob.send("POST", url, null, 409);
        alice.send("PUT", "/api/posts/" + lostId,
                postBody("LOST", categoryId, "null"), 409);
    }

    @Test
    void rejectedHandoverKeepsPostsActiveAndCanBeRequestedAgain()
            throws Exception {
        long id = confirmedMatch();
        String url = "/api/matches/" + id + "/handover";
        bob.post(url, null);

        String rejected = alice.post(url + "/reject", null);
        assertEquals("CANCELLED",
                JsonPath.read(rejected, "$.handoverStatus"));
        assertEquals("MATCHED",
                JsonPath.read(rejected, "$.lostPost.status"));

        bob.post(url, null);
        assertEquals("COMPLETED", JsonPath.read(
                alice.post(url + "/confirm", null), "$.handoverStatus"));
    }

    @Test
    void handoverNeedsAConfirmedMatchAndItsOwners() throws Exception {
        alice.createPost("LOST");
        bob.createPost("FOUND");
        long id = bob.latestMatch();
        String url = "/api/matches/" + id;
        Client eve = signIn("eve");

        bob.send("POST", url + "/handover", null, 409);
        eve.send("GET", url, null, 403);
        eve.send("POST", url + "/handover", null, 403);
        eve.respond(id, "CONFIRMED", 403);
        assertEquals(0, size(eve.get("/api/matches/with/" + bob.userId)));
        assertEquals(id, number(
                alice.get("/api/matches/with/" + bob.userId), "$[0].matchId"));
        bob.send("GET", "/api/matches/999999", null, 404);

        bob.respond(id, "REJECTED", 200);
        alice.respond(id, "CONFIRMED", 409);
        assertEquals(0, size(
                alice.get("/api/matches/with/" + bob.userId)));
    }

    @Test
    void anotherConfirmedMatchIsClosedWhenThePostIsCompleted()
            throws Exception {
        alice.createPost("LOST");
        bob.createPost("FOUND");
        long bobMatch = bob.latestMatch();
        Client eve = signIn("eve");
        long evePost = eve.createPost("FOUND");
        long eveMatch = eve.latestMatch();

        for (long match : new long[] {bobMatch, eveMatch}) {
            alice.respond(match, "CONFIRMED", 200);
        }
        bob.respond(bobMatch, "CONFIRMED", 200);
        eve.respond(eveMatch, "CONFIRMED", 200);
        assertEquals("MATCHED", eve.status(evePost));

        // Only one of the finders can be handing over the item.
        bob.post("/api/matches/" + bobMatch + "/handover", null);
        assertEquals(List.of(), actions(eve.match(eveMatch)));
        eve.send("POST", "/api/matches/" + eveMatch + "/handover", null, 409);

        alice.post("/api/matches/" + bobMatch + "/handover/confirm", null);
        assertEquals("REJECTED",
                JsonPath.read(eve.match(eveMatch), "$.status"));
        assertEquals("PUBLISHED", eve.status(evePost));
    }

    @Test
    void onlyTheOwnerDeletesAPostWithItsLikesAndReports() throws Exception {
        long id = alice.createPost("LOST");
        String url = "/api/posts/" + id;
        bob.post(url + "/like", null);

        jdbcTemplate.update("INSERT INTO reports (reporterid, "
                + "reported_postid, reason, status, created_at) "
                + "VALUES (?, ?, 'Spam', 'PENDING', CURRENT_TIMESTAMP)",
                bob.userId, id);
        long reportId = reportRepository.findAllByReportedPostId(id)
                .get(0).getId();

        bob.send("DELETE", url, null, 403);
        new Client().send("DELETE", url, null, 403);
        alice.get(url);

        alice.send("DELETE", url, null, 204);
        alice.send("GET", url, null, 404);
        alice.send("DELETE", url, null, 404);
        assertFalse(alice.canBrowse(id));
        assertEquals(0, size(alice.get("/api/posts/my-posts")));

        Report kept = reportRepository.findById(reportId).orElseThrow();
        assertNull(kept.getReportedPostId());
        assertEquals(alice.userId, kept.getReportedUserId());
        assertEquals("Deleted post: Black leather wallet",
                kept.getDescription());
    }

    @Test
    void deletingAMatchedPostReleasesTheOtherPost() throws Exception {
        long id = confirmedMatch();
        String url = "/api/matches/" + id + "/handover";
        long lostId = number(alice.match(id), "$.lostPost.postId");
        long foundId = number(alice.match(id), "$.foundPost.postId");

        // Not while the other user waits for an answer.
        bob.post(url, null);
        alice.send("DELETE", "/api/posts/" + lostId, null, 409);
        bob.send("DELETE", "/api/posts/" + foundId, null, 409);
        alice.post(url + "/reject", null);

        alice.send("DELETE", "/api/posts/" + lostId, null, 204);
        assertEquals("PUBLISHED", bob.status(foundId));
        bob.send("GET", "/api/matches/" + id, null, 404);
        assertEquals("alice deleted the post that matched "
                        + "Black leather wallet.",
                JsonPath.read(bob.get("/api/notifications/" + bob.userId),
                        "$[0].content"));

        // The other post is matched again as usual.
        alice.createPost("LOST");
        bob.respond(bob.latestMatch(), "CONFIRMED", 200);
        bob.send("DELETE", "/api/posts/" + foundId, null, 204);
    }

    @Test
    void aPostWithAnotherConfirmedMatchStaysMatched() throws Exception {
        long lostId = alice.createPost("LOST");
        long bobPost = bob.createPost("FOUND");
        Client eve = signIn("eve");
        eve.createPost("FOUND");
        String withAlice = "/api/matches/with/" + alice.userId;
        long bobMatch = number(bob.get(withAlice), "$[0].matchId");
        long eveMatch = number(eve.get(withAlice), "$[0].matchId");
        for (long match : new long[] {bobMatch, eveMatch}) {
            alice.respond(match, "CONFIRMED", 200);
        }
        bob.respond(bobMatch, "CONFIRMED", 200);
        eve.respond(eveMatch, "CONFIRMED", 200);

        bob.send("DELETE", "/api/posts/" + bobPost, null, 204);
        assertEquals("MATCHED", alice.status(lostId));
        assertEquals("CONFIRMED",
                JsonPath.read(eve.match(eveMatch), "$.status"));
    }

    @Test
    void aCompletedPostCannotBeDeleted() throws Exception {
        long id = confirmedMatch();
        long lostId = number(alice.match(id), "$.lostPost.postId");
        bob.post("/api/matches/" + id + "/handover", null);
        alice.post("/api/matches/" + id + "/handover/confirm", null);

        alice.send("DELETE", "/api/posts/" + lostId, null, 409);
        assertEquals("COMPLETED", alice.status(lostId));
    }

    @Test
    void passwordsNeedLettersNumbersAndSymbols() throws Exception {
        for (String weak : List.of("a1@", "password@", "password1",
                "12345678@", "pass word1")) {
            new Client().send("POST", "/api/auth/register",
                    registerBody("", newPhone())
                            .replace("test-password1", weak), 400);
        }
        new Client().send("POST", "/api/auth/register",
                registerBody("", newPhone())
                        .replace("test-password1", "كلمةسر1@#"), 201);
    }

    private String registerBody(String email, String phone) {
        return """
                {"userName":"Phone User","email":"%s","phoneNum":"%s",
                 "password":"test-password1","dateOfBirth":"2000-01-01",
                 "governorate":"Cairo"}
                """.formatted(email, phone);
    }

    private static String login(String field, String value, String password) {
        return "{\"%s\":\"%s\",\"password\":\"%s\"}"
                .formatted(field, value, password);
    }

    private static String newPhone() {
        return "010" + String.format("%08d",
                Math.floorMod(UUID.randomUUID().hashCode(), 100_000_000));
    }

    @Test
    void aPhoneNumberIsEnoughToRegisterAndUseTheApp() throws Exception {
        String phone = newPhone();
        Client user = new Client();
        user.send("POST", "/api/auth/register", registerBody("", phone), 201);

        // The same number in any form is one login.
        user.send("POST", "/api/auth/register",
                registerBody("", "+2" + phone), 409);
        user.send("POST", "/api/auth/login",
                login("login", phone, "wrong-password"), 401);
        user.post("/api/auth/login",
                login("login", "+2" + phone, "test-password1"));

        String profile = user.get("/api/auth/profile");
        user.userId = number(profile, "$.userId");
        assertEquals(phone, JsonPath.read(profile, "$.phoneNum"));
        assertNull(JsonPath.read(profile, "$.email"));
        assertNull(JsonPath.read(user.get("/api/auth/me"), "$.email"));

        // Everything that identifies the user works without an email.
        long postId = user.createPost("LOST");
        assertEquals(postId, number(user.get("/api/posts/my-posts"), "$[0].postId"));
        user.send("PUT", "/api/posts/" + postId,
                postBody("LOST", categoryId, "null"), 200);
        alice.send("PUT", "/api/posts/" + postId,
                postBody("LOST", categoryId, "null"), 403);
        alice.get("/api/posts/" + postId);

        bob.createPost("FOUND");
        user.respond(user.latestMatch(), "CONFIRMED", 200);

        long chat = user.openChatWith(alice);
        user.sendMessage(chat, "hello");
        assertEquals(List.of("hello"), alice.messages(chat));

        // The only login cannot be removed, but changing it keeps the session.
        String body = """
                {"userName":"Phone User","phoneNum":"%s"}
                """;
        user.send("PUT", "/api/auth/profile", body.formatted(""), 409);
        String newPhone = newPhone();
        user.send("PUT", "/api/auth/profile", body.formatted(newPhone), 200);
        assertEquals(newPhone, JsonPath.read(
                user.get("/api/auth/profile"), "$.phoneNum"));
        new Client().send("POST", "/api/auth/login",
                login("login", phone, "test-password1"), 401);
        new Client().post("/api/auth/login",
                login("login", newPhone, "test-password1"));
    }

    @Test
    void anAccountWithBothSignsInWithEither() throws Exception {
        String email = "both-" + UUID.randomUUID() + "@example.com";
        String phone = newPhone();
        Client user = new Client();
        user.send("POST", "/api/auth/register",
                registerBody(email, phone), 201);

        for (String value : List.of(phone, email, email.toUpperCase())) {
            Client session = new Client();
            session.post("/api/auth/login",
                    login("login", value, "test-password1"));
            assertEquals(email, JsonPath.read(
                    session.get("/api/auth/profile"), "$.email"));
        }

        // Older app versions still work.
        new Client().post("/api/auth/login",
                login("email", email, "test-password1"));

        user.send("POST", "/api/auth/register",
                registerBody("", phone), 409);
        user.send("POST", "/api/auth/register",
                registerBody(email, ""), 409);
    }

    @Test
    void registrationNeedsAValidEmailOrPhone() throws Exception {
        Client user = new Client();
        user.send("POST", "/api/auth/register", registerBody("", " "), 400);
        user.send("POST", "/api/auth/register",
                registerBody("not-an-email", newPhone()), 400);
        user.send("POST", "/api/auth/register",
                registerBody("", "12345"), 409);
        user.send("POST", "/api/auth/login",
                login("login", " ", "test-password1"), 400);
    }

    @Test
    void aNumberSharedByOldAccountsIsNotALogin() throws Exception {
        String phone = newPhone();
        for (Client client : List.of(alice, bob)) {
            NormalUser user = userRepository.findById(client.userId)
                    .orElseThrow();
            user.setPhoneNum(phone);
            userRepository.save(user);
        }

        new Client().send("POST", "/api/auth/login",
                login("login", phone, "test-password1"), 401);

        // Their profile can still be saved without changing the number.
        alice.send("PUT", "/api/auth/profile", """
                {"userName":"Alice","phoneNum":"%s"}
                """.formatted(phone), 200);
    }
}
